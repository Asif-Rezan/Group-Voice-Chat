'use strict';
const {initializeApp}=require('firebase-admin/app');
const {getFirestore,Timestamp}=require('firebase-admin/firestore');
const {onCall,HttpsError}=require('firebase-functions/v2/https');
const {setGlobalOptions}=require('firebase-functions/v2');
const {createHmac}=require('node:crypto');
const D=require('./domain');
initializeApp();setGlobalOptions({region:'asia-south1',maxInstances:3});
const db=getFirestore();
const accountRef=uid=>db.doc(`accounts/${uid}`);
const publicProfile=s=>({name:s.user.name,id:s.user.id,avatar:s.user.avatar,country:s.user.country,signature:s.user.signature,registered:s.user.registered});
const read=async(ctx,ref)=>{const snap=await ctx.tx.get(ref);return snap.exists?snap.data():null;};
function context(tx){const writes=[];return {tx,set:(...args)=>writes.push(()=>tx.set(...args)),delete:(ref)=>writes.push(()=>tx.delete(ref)),commit:()=>writes.forEach(f=>f())};}
const authenticate=request=>{if(!request.auth)throw new HttpsError('unauthenticated','Sign in to continue.');return request.auth.uid;};
function wrap(fn){return onCall({timeoutSeconds:60},async request=>{try{return await fn(request);}catch(e){if(e instanceof HttpsError)throw e;if(e instanceof D.DomainError)throw new HttpsError(e.code,e.message);console.error('Backend operation failed',{name:e.name,code:e.code});throw new HttpsError('internal','The operation could not be completed. Please retry.');}});}
exports.bootstrapAccount=wrap(async request=>{
 const uid=authenticate(request);
 return db.runTransaction(async tx=>{const ctx=context(tx);let state=await read(ctx,accountRef(uid));if(!state){state=D.initialAccount(uid,request.auth.token.name||'New friend');ctx.set(accountRef(uid),state);ctx.set(db.doc(`profiles/${uid}`),publicProfile(state));}ctx.commit();return {ok:true};});
});
exports.loungeCommand=wrap(async request=>{
 const uid=authenticate(request),input=request.data||{},type=D.text(input.type,40),p=input.payload||{},operation=D.text(input.requestId,100);
 D.fail(/^[A-Za-z0-9_-]+$/.test(operation),'Invalid operation ID.','invalid-argument');
 return db.runTransaction(async tx=>{
  const ctx=context(tx),now=new Date();const opRef=db.doc(`accounts/${uid}/operations/${operation}`);
  if(await read(ctx,opRef))return {ok:true,replayed:true};
  const s=await read(ctx,accountRef(uid));D.fail(s,'Initialize your account first.');
  const last=s.lastRequestAt||0;D.fail(now.getTime()-last>=150,'Please wait before trying again.','resource-exhausted');
  D.expireItems(s,now);
  switch(type){
   case 'profile':s.user=D.profile(p.user,uid);ctx.set(db.doc(`profiles/${uid}`),publicProfile(s));break;
   case 'follow':D.text(p.id,128);D.fail(await read(ctx,db.doc(`rooms/${p.id}`)),'Room not found.','not-found');s.followed=s.followed.includes(p.id)?s.followed.filter(x=>x!==p.id):[...s.followed,p.id].slice(-100);break;
   case 'visit':D.text(p.id,128);D.fail(await read(ctx,db.doc(`rooms/${p.id}`)),'Room not found.','not-found');s.visited=[p.id,...s.visited.filter(x=>x!==p.id)].slice(0,30);s.activityData.lastVisitDate=D.day(now);s.activityData[`quest:visit:${D.day(now)}`]='1';break;
   case 'createRoom':{
    const owned=await tx.get(db.collection('rooms').where('ownerUid','==',uid).limit(1));D.fail(owned.empty,'You already own a room.');
    const id=db.collection('rooms').doc().id;
    ctx.set(db.doc(`rooms/${id}`),{id,name:D.text(p.name,30),description:D.text(p.description||'Welcome home',200),avatar:D.media(p.emoji||'🎙️'),country:s.user.country,people:0,style:0,ownerUid:uid,createdAt:now.toISOString(),seats:Array.from({length:15},()=>({uid:null,locked:false})),games:true,invite:true});break;
   }
   case 'publish':{
    const id=db.collection('moments').doc().id;
    ctx.set(db.doc(`moments/${id}`),{id,authorUid:uid,author:s.user.name,avatar:s.user.avatar,content:D.text(p.content,200),topic:D.text(p.topic||'Daily life',50),illustration:p.illustration?D.media(p.illustration):'',createdAt:now.toISOString(),likes:0});s.activityData[`quest:post:${D.day(now)}`]='1';break;
   }
   case 'like':{
    const ref=db.doc(`moments/${D.text(p.id,128)}`),post=await read(ctx,ref);D.fail(post,'Moment not found.','not-found');const liked=s.likedMomentIds||[];const removing=liked.includes(p.id);s.likedMomentIds=removing?liked.filter(x=>x!==p.id):[...liked,p.id].slice(-200);ctx.set(ref,{...post,likes:Math.max(0,post.likes+(removing?-1:1))});s.activityData.lastLikeDate=D.day(now);s.activityData[`quest:like:${D.day(now)}`]=String(Math.min(5,Number(s.activityData[`quest:like:${D.day(now)}`]||0)+(removing?0:1)));break;
   }
   case 'deleteMoment':{const ref=db.doc(`moments/${D.text(p.id,128)}`),post=await read(ctx,ref);D.fail(post?.authorUid===uid,'You can only delete your own posts.','permission-denied');ctx.delete(ref);break;}
   case 'message':await sendMessage(ctx,uid,s,p,now,operation);break;
   case 'gift':{
    const roomRef=db.doc(`rooms/${D.text(p.roomId,128)}`),room=await read(ctx,roomRef);D.fail(room,'Room not found.');const member=await read(ctx,db.doc(`rooms/${p.roomId}/members/${uid}`));D.fail(member&&member.expiresAt.toMillis()>now.getTime(),'Join this room first.');
    const gift=D.gifts[p.id];D.fail(gift,'Unknown gift.');const quantity=D.integer(p.quantity,1,99),cost=gift[0]*quantity;D.credit(s,-cost,`Gift · ${gift[1]} ×${quantity}`,now);s.activityData[`quest:gift:${D.day(now)}`]=String(Number(s.activityData[`quest:gift:${D.day(now)}`]||0)+cost);
    ctx.set(db.doc(`rooms/${p.roomId}/messages/${operation}`),{text:`${s.user.name} sent ${gift[2]} ${gift[1]} ×${quantity}`,senderUid:uid,time:now.toISOString(),kind:'gift'});break;
   }
   case 'community':await community(ctx,uid,s,p,now);break;
   default:D.applyPrivate(s,type,p,now,{demoCredits:process.env.FUNCTIONS_EMULATOR==='true'||process.env.ENABLE_DEMO_CREDITS==='true'});
    if(type==='activity'&&p.key==='Feedback')ctx.set(db.collection('feedback').doc(),{uid,message:p.value,time:now.toISOString()});
  }
  s.lastRequestAt=now.getTime();
  D.fail(Buffer.byteLength(JSON.stringify(s))<700000,'Your account has reached its storage limit. Contact support.');
  ctx.set(accountRef(uid),s);ctx.set(opRef,{createdAt:Timestamp.fromDate(now),expiresAt:Timestamp.fromMillis(now.getTime()+7*86400000),type});ctx.commit();return {ok:true};
 });
});
async function sendMessage(ctx,uid,s,p,now,operation){
 const conversation=D.text(p.conversation,200),message=D.text(p.text,1000,'Message');
 const room=await read(ctx,db.doc(`rooms/${conversation}`));
 if(room){const member=await read(ctx,db.doc(`rooms/${conversation}/members/${uid}`));D.fail(member&&member.expiresAt.toMillis()>now.getTime(),'Join the room before chatting.');ctx.set(db.doc(`rooms/${conversation}/messages/${operation}`),{senderUid:uid,text:message,time:now.toISOString()});return;}
 if(conversation.startsWith('user:')){
  const other=conversation.slice(5);D.fail(other!==uid,'Choose another person.');const recipient=await read(ctx,accountRef(other));D.fail(recipient?.user.registered,'Profile not found.','not-found');D.fail(s.activityData[`blocked:${other}`]!=='yes'&&recipient.activityData[`blocked:${uid}`]!=='yes','This conversation is unavailable.','permission-denied');
  const channelId=[uid,other].sort().join('_');ctx.set(db.doc(`channels/${channelId}`),{members:[uid,other],kind:'direct',updatedAt:now.toISOString()},{merge:true});ctx.set(db.doc(`channels/${channelId}/messages/${operation}`),{senderUid:uid,text:message,time:now.toISOString()});return;
 }
 if(conversation.startsWith('family:')){const id=conversation.slice(7),family=await read(ctx,db.doc(`families/${id}`));D.fail(family?.members.includes(uid),'Join this family before chatting.');ctx.set(db.doc(`channels/family_${id}`),{members:family.members,kind:'family',familyId:id,title:family.name,updatedAt:now.toISOString()},{merge:true});ctx.set(db.doc(`channels/family_${id}/messages/${operation}`),{senderUid:uid,text:message,time:now.toISOString()});return;}
 if(conversation==='Contact us'){ctx.set(db.collection('feedback').doc(),{uid,message,time:now.toISOString()});return;}
 throw new D.DomainError('Open a profile to start a conversation.');
}
async function community(ctx,uid,s,p,now){
 const action=D.text(p.action,60),f=p.fields||{},d=s.activityData;
 if(action.startsWith('person.')){
  const other=D.text(f.id,128);D.fail(other!==uid,'Choose another profile.');const ref=accountRef(other),target=await read(ctx,ref);D.fail(target?.user.registered,'Profile not found.');const key=`friend:${other}`,theirs=`friend:${uid}`;
  if(action==='person.block'){d[`blocked:${other}`]=d[`blocked:${other}`]==='yes'?'no':'yes';if(d[`blocked:${other}`]==='yes'){delete d[key];delete target.activityData[theirs];delete d[`follow:${other}`];}}
  else if(action==='person.report'){ctx.set(db.collection('reports').doc(),{reporter:uid,target:other,reason:D.text(f.reason,200),time:now.toISOString()});d[`report:${other}`]='saved';}
  else {
   D.fail(d[`blocked:${other}`]!=='yes'&&target.activityData[`blocked:${uid}`]!=='yes','This profile is unavailable.','permission-denied');
   switch(action){case 'person.follow':d[`follow:${other}`]=d[`follow:${other}`]==='yes'?'no':'yes';break;case 'person.invite':D.fail(d[key]!=='friend','Already friends.');d[key]='outgoing';target.activityData[theirs]='incoming';break;case 'person.accept':D.fail(d[key]==='incoming'&&target.activityData[theirs]==='outgoing','No invitation.');d[key]='friend';target.activityData[theirs]='friend';break;case 'person.remove':delete d[key];delete target.activityData[theirs];break;default:throw new D.DomainError('Unsupported friendship action.');}
  }
  ctx.set(ref,target);return;
 }
 if(action==='room.settings'){
  const ref=db.doc(`rooms/${D.text(f.id,128)}`),room=await read(ctx,ref);D.fail(room?.ownerUid===uid,'Only the owner can edit this room.','permission-denied');ctx.set(ref,{...room,name:D.text(f.name,30),description:D.text(f.description,200),games:f.games==='yes',invite:f.invite==='yes'});d[`room:${f.id}:games`]=f.games==='yes'?'yes':'no';d[`room:${f.id}:invite`]=f.invite==='yes'?'yes':'no';return;
 }
 if(action==='family.create'){
  D.fail(!d['family.id'],'Leave your family first.');const name=D.text(f.name,20),announcement=D.text(f.announcement,500),id=db.collection('families').doc().id;D.credit(s,-200000,'Family creation',now);ctx.set(db.doc(`families/${id}`),{name,announcement,cover:D.media(f.cover||'🏰'),ownerUid:uid,members:[uid],honor:0,createdAt:now.toISOString()});Object.assign(d,{Family:name,'family.id':id,'family.role':'Owner','family.announcement':announcement,'family.cover':f.cover||'🏰'});return;
 }
 if(action==='family.join'){
  D.fail(!d['family.id'],'Leave your family first.');let id=f.id;
  if(!id){const query=await ctx.tx.get(db.collection('families').where('name','==',D.text(f.name,20)).limit(1));D.fail(!query.empty,'Family not found.');id=query.docs[0].id;}
  const ref=db.doc(`families/${id}`),family=await read(ctx,ref);D.fail(family&&family.members.length<50,'Family is unavailable or full.');family.members=[...new Set([...family.members,uid])];ctx.set(ref,family);ctx.set(db.doc(`channels/family_${id}`),{members:family.members,kind:'family',familyId:id,title:family.name,updatedAt:now.toISOString()},{merge:true});Object.assign(d,{Family:family.name,'family.id':id,'family.role':'Member','family.announcement':family.announcement,'family.cover':family.cover});return;
 }
 if(action==='family.leave'||action==='family.edit'){
  const id=d['family.id'];D.fail(id,'No family.');const ref=db.doc(`families/${id}`),family=await read(ctx,ref);D.fail(family,'Family not found.');
  if(action==='family.edit'){D.fail(family.ownerUid===uid,'Only the owner may edit.','permission-denied');family.announcement=D.text(f.announcement,500);d['family.announcement']=family.announcement;ctx.set(ref,family);return;}
  family.members=family.members.filter(id=>id!==uid);if(family.ownerUid===uid){D.fail(family.members.length===0,'Transfer ownership before leaving a family with members.');ctx.delete(ref);}else ctx.set(ref,family);ctx.set(db.doc(`channels/family_${id}`),{members:family.members},{merge:true});for(const key of ['Family','family.id','family.role','family.announcement','family.cover'])delete d[key];return;
 }
 if(action.startsWith('verification.')){const role=D.text(f.role,12);D.fail(['Host','Agency'].includes(role),'Invalid application role.');if(action==='verification.cancel'){delete d[`verification.${role}.status`];ctx.set(db.doc(`applications/${uid}_${role}`),{uid,role,status:'Withdrawn'},{merge:true});}else{D.fail(action==='verification.submit','Unknown application action.');const application={uid,role,status:'Pending',name:D.text(f.name,40),contact:D.text(f.contact,80),introduction:D.text(f.introduction,500),date:now.toISOString()};ctx.set(db.doc(`applications/${uid}_${role}`),application);for(const key of ['status','name','contact','introduction','date'])d[`verification.${role}.${key}`]=application[key];}return;}
 if(action==='cp.invite'){
  D.fail(!d.CP,'You already have a relationship.');const targetId=f.id;D.fail(targetId,'Select a real profile before inviting.');const other=await read(ctx,accountRef(targetId));D.fail(other&&!other.activityData.CP,'This profile is unavailable.');D.fail(other.activityData[`blocked:${uid}`]!=='yes'&&d[`blocked:${targetId}`]!=='yes','This profile is unavailable.');d['cp.invite']=other.user.name;d['cp.inviteId']=targetId;other.activityData['cp.incomingId']=uid;other.activityData['cp.incomingName']=s.user.name;ctx.set(accountRef(targetId),other);return;
 }
 if(action==='cp.accept'){
  const otherId=d['cp.incomingId'];D.fail(otherId&&!d.CP,'No CP invitation.');const other=await read(ctx,accountRef(otherId));D.fail(other?.activityData['cp.inviteId']===uid&&!other.activityData.CP,'Invitation expired.');Object.assign(d,{CP:other.user.name,'cp.partnerId':otherId,'cp.since':now.toISOString(),'cp.points':'0'});Object.assign(other.activityData,{CP:s.user.name,'cp.partnerId':uid,'cp.since':now.toISOString(),'cp.points':'0'});delete d['cp.incomingId'];delete d['cp.incomingName'];delete other.activityData['cp.invite'];delete other.activityData['cp.inviteId'];ctx.set(accountRef(otherId),other);return;
 }
 if(action==='cp.decline'){
  const otherId=d['cp.incomingId'];if(otherId){const other=await read(ctx,accountRef(otherId));if(other?.activityData['cp.inviteId']===uid){delete other.activityData['cp.invite'];delete other.activityData['cp.inviteId'];ctx.set(accountRef(otherId),other);}}delete d['cp.incomingId'];delete d['cp.incomingName'];return;
 }
 if(action==='cp.cancel'){
  const otherId=d['cp.inviteId'];if(otherId){const other=await read(ctx,accountRef(otherId));if(other?.activityData['cp.incomingId']===uid){delete other.activityData['cp.incomingId'];delete other.activityData['cp.incomingName'];ctx.set(accountRef(otherId),other);}}delete d['cp.inviteId'];delete d['cp.invite'];return;
 }
 if(action==='cp.gift'||action==='cp.unlink'){
  const otherId=d['cp.partnerId'];D.fail(otherId,'No relationship.');const other=await read(ctx,accountRef(otherId));D.fail(other?.activityData['cp.partnerId']===uid,'Relationship unavailable.');
  if(action==='cp.gift'){D.credit(s,-100,'CP gift',now);const points=Number(d['cp.points']||0)+100;d['cp.points']=String(points);other.activityData['cp.points']=String(points);}else for(const account of [s,other])for(const key of ['CP','cp.partnerId','cp.since','cp.points'])delete account.activityData[key];ctx.set(accountRef(otherId),other);return;
 }
 throw new D.DomainError('Unsupported community action.');
}
exports.rtcConfiguration=wrap(async request=>{
 authenticate(request);const iceServers=[{urls:['stun:stun.l.google.com:19302']}];
 if(process.env.TURN_URLS&&process.env.TURN_SHARED_SECRET){const username=`${Math.floor(Date.now()/1000)+3600}:${request.auth.uid}`;const credential=createHmac('sha1',process.env.TURN_SHARED_SECRET).update(username).digest('base64');iceServers.push({urls:process.env.TURN_URLS.split(','),username,credential});}
 return {iceServers,relayConfigured:iceServers.length>1};
});
exports.roomPresence=wrap(async request=>{
 const uid=authenticate(request),p=request.data||{},roomId=D.text(p.roomId,128),action=D.text(p.action,20);
 return db.runTransaction(async tx=>{
  const ctx=context(tx),now=Date.now(),ref=db.doc(`rooms/${roomId}`),room=await read(ctx,ref);D.fail(room,'Room not found.','not-found');
  const account=await read(ctx,accountRef(uid));D.fail(account?.user.registered,'Complete your profile first.');
  const memberRef=db.doc(`rooms/${roomId}/members/${uid}`),existing=await read(ctx,memberRef);
  let member=existing||{uid,name:account.user.name,avatar:account.user.avatar,seat:null,muted:true};
  const seats=room.seats||Array.from({length:15},()=>({uid:null,locked:false}));
  if(action==='join'){
   if(account.activeRoom&&account.activeRoom!==roomId){const oldRef=db.doc(`rooms/${account.activeRoom}`),old=await read(ctx,oldRef);if(old){old.seats=old.seats.map(s=>s.uid===uid?{...s,uid:null}:s);old.people=Math.max(0,(old.people||0)-1);ctx.set(oldRef,old);ctx.delete(db.doc(`rooms/${account.activeRoom}/members/${uid}`));}}
   if(!existing)room.people=(room.people||0)+1;account.activeRoom=roomId;
  }else{D.fail(existing,'Join the room first.');}
  if(action==='seat'){
   if(p.seat!==null){D.integer(p.seat,0,14);D.fail(!seats[p.seat].locked,'This seat is locked.');const occupied=seats[p.seat].uid;if(occupied&&occupied!==uid){const occupant=await read(ctx,db.doc(`rooms/${roomId}/members/${occupied}`));D.fail(!occupant||occupant.expiresAt.toMillis()<=now,'This seat is occupied.');}}
   for(const seat of seats)if(seat.uid===uid)seat.uid=null;
   if(p.seat!==null)seats[p.seat].uid=uid;member.seat=p.seat;member.muted=true;
  }else if(action==='mute'){D.fail(member.seat!==null,'Choose a seat first.');D.fail(typeof p.muted==='boolean','Invalid mute state.');member.muted=p.muted;}
  else if(action==='lock'){
   D.fail(room.ownerUid===uid,'Only the owner can lock seats.','permission-denied');D.integer(p.seat,0,14);const occupied=seats[p.seat].uid;
   if(occupied){const occupantRef=db.doc(`rooms/${roomId}/members/${occupied}`),occupant=await read(ctx,occupantRef);if(occupant){occupant.seat=null;occupant.muted=true;ctx.set(occupantRef,occupant);}if(occupied===uid){member.seat=null;member.muted=true;}}
   seats[p.seat]={uid:null,locked:!seats[p.seat].locked};
  }else D.fail(['join','heartbeat','leave'].includes(action),'Unknown presence action.');
  if(action==='leave'){for(const seat of seats)if(seat.uid===uid)seat.uid=null;room.people=Math.max(0,(room.people||0)-1);ctx.delete(memberRef);if(account.activeRoom===roomId)delete account.activeRoom;}
  else{
   if(existing?.seat!==null&&existing?.muted===false&&existing?.lastMicAt){const minutes=Math.min(1,Math.floor((now-existing.lastMicAt.toMillis())/60000));if(minutes>0){const day=D.day(new Date(now)),key=`mic:${day}`;account.activityData[key]=String(Number(account.activityData[key]||0)+minutes);account.activityData[`quest:mic:${day}`]=account.activityData[key];member.lastMicAt=Timestamp.fromMillis(now);}}
   if(member.seat!==null&&!member.muted&&!member.lastMicAt)member.lastMicAt=Timestamp.fromMillis(now);if(member.muted||member.seat===null)delete member.lastMicAt;
   member.lastSeen=Timestamp.fromMillis(now);member.expiresAt=Timestamp.fromMillis(now+90000);ctx.set(memberRef,member);
  }
  room.seats=seats;ctx.set(ref,room);ctx.set(accountRef(uid),account);ctx.commit();return {ok:true};
 });
});
