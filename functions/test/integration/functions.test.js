const {test}=require('node:test');const assert=require('node:assert/strict');const {setTimeout:wait}=require('node:timers/promises');
const project='demo-group-voice-chat';let serial=0;
async function user(label){const response=await fetch(`http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signUp?key=fake-key`,{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({email:`${label}-${Date.now()}@voice.test`,password:'Local-test-password-123',returnSecureToken:true})});const data=await response.json();assert.ok(data.idToken,JSON.stringify(data));return {token:data.idToken,uid:data.localId};}
async function call(user,name,data){const response=await fetch(`http://127.0.0.1:5001/${project}/asia-south1/${name}`,{method:'POST',headers:{'content-type':'application/json',authorization:`Bearer ${user.token}`},body:JSON.stringify({data})});return response.json();}
async function command(user,type,payload={},id){await wait(175);return call(user,'loungeCommand',{type,payload,requestId:id||`test_${Date.now()}_${serial++}`});}
const p=name=>({name,gender:'Male',birthday:'1998-01-01',country:'Bangladesh',signature:'Hello',avatar:'🧑'});
test('Authenticated bootstrap, profile, rooms, seat ownership and idempotent wallet',async()=>{
 const a=await user('owner'),b=await user('friend');
 for(const [u,name] of [[a,'Owner'],[b,'Friend']]){assert.equal((await call(u,'bootstrapAccount',{})).result.ok,true);assert.equal((await command(u,'profile',{user:p(name)})).result.ok,true);}
 assert.equal((await command(a,'createRoom',{name:'Integration room',description:'Test room',emoji:'🎙️'})).result.ok,true);
 const {initializeApp,getApps}=require('firebase-admin/app');const {getFirestore}=require('firebase-admin/firestore');if(!getApps().length)initializeApp({projectId:project});const db=getFirestore();const rooms=await db.collection('rooms').where('ownerUid','==',a.uid).get();const roomId=rooms.docs[0].id;
 assert.equal((await call(a,'roomPresence',{roomId,action:'join'})).result.ok,true);assert.equal((await call(b,'roomPresence',{roomId,action:'join'})).result.ok,true);
 assert.equal((await call(a,'roomPresence',{roomId,action:'seat',seat:0})).result.ok,true);assert.equal((await call(b,'roomPresence',{roomId,action:'seat',seat:0})).error.status,'FAILED_PRECONDITION');
 const id=`credit_${Date.now()}`;assert.equal((await command(a,'demoCoins',{amount:100000},id)).result.ok,true);assert.equal((await command(a,'demoCoins',{amount:100000},id)).result.replayed,true);assert.equal((await db.doc(`accounts/${a.uid}`).get()).data().balance,100000);
 assert.equal((await command(a,'buy',{id:'crown',price:0})).result.ok,true);assert.equal((await db.doc(`accounts/${a.uid}`).get()).data().balance,88000);
 assert.equal((await command(b,'deleteMoment',{id:'missing'})).error.status,'PERMISSION_DENIED');
 assert.equal((await command(a,'community',{action:'person.invite',fields:{id:b.uid}})).result.ok,true);assert.equal((await command(b,'community',{action:'person.accept',fields:{id:a.uid}})).result.ok,true);
 assert.equal((await command(a,'message',{conversation:`user:${b.uid}`,text:'Hello from integration test'})).result.ok,true);
 const channel=[a.uid,b.uid].sort().join('_');assert.equal((await db.collection(`channels/${channel}/messages`).get()).size,1);
 assert.equal((await command(b,'community',{action:'person.block',fields:{id:a.uid}})).result.ok,true);assert.equal((await command(a,'message',{conversation:`user:${b.uid}`,text:'Blocked'})).error.status,'PERMISSION_DENIED');
 assert.equal((await call(a,'roomPresence',{roomId,action:'leave'})).result.ok,true);assert.equal((await db.doc(`rooms/${roomId}`).get()).data().seats[0].uid,null);
});
