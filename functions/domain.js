'use strict';
class DomainError extends Error { constructor(message,code='failed-precondition'){ super(message); this.code=code; } }
const fail=(condition,message,code)=>{if(!condition)throw new DomainError(message,code);};
const text=(value,max,label='Text')=>{fail(typeof value==='string' && value.trim().length>0 && value.length<=max,`${label} must contain 1–${max} characters.`,'invalid-argument');return value.trim();};
const integer=(value,min,max)=>{fail(Number.isSafeInteger(value)&&value>=min&&value<=max,'Invalid numeric value.','invalid-argument');return value;};
const shop={phoenix:[23999,'Cars','Golden phoenix'],eagle:[23999,'Cars','Celestial eagle'],lion:[23999,'Cars','Royal guardian'],castle:[23999,'Cars','Dream palace'],crown:[12000,'Frame','Royal crown'],wings:[16000,'Frame','Angel wings'],rose:[8000,'Relationship','Rose garden'],heart:[8000,'Relationship','Sweetheart'],galaxy:[6000,'Theme','Midnight galaxy'],palace:[6000,'Theme','Golden palace'],bubble:[2000,'Bubble','Cloud nine'],rainbow:[2000,'Bubble','Rainbow dream'],room:[10000,'Room Capacity','Royal room']};
for(const item of require('./reference_catalog.json')) shop[item.id]=[item.price,item.category,item.name];
const gifts={
 'royal-couple':[1000,'Royal Couple Romance','💞'],'stardust-angel':[1000,'Golden Stardust','🧚'],peach:[10,'Sweet peach','🍑'],moon:[9999,'Eid wishes','🌙'],carriage:[12999,'Royal carriage','🎠'],mosque:[19999,'Golden palace','🕌'],coffee:[20,'Coffee','☕'],cola:[20,'Cola','🥤'],juice:[30,'Fresh juice','🧃'],melon:[50,'Watermelon','🍉']};
for(const item of require('./reference_gifts.json')) gifts[item.id]=[item.price,item.name,item.emoji];
const day=now=>now.toISOString().slice(0,10);
function initialAccount(uid,name='New friend') {return {version:1,user:{name,id:uid,gender:'Male',birthday:'1998-03-07',country:'Bangladesh',signature:'Welcome home',avatar:'🧑',registered:false},signedIn:true,balance:0,rooms:[],followed:[],visited:[],moments:[],chats:{},transactions:[],inventory:[],equipped:{},quests:[],lastCheckIn:'',checkInDays:0,giftNotice:true,relationshipDisplay:true,language:'English',activityData:{},likedMomentIds:[]};}
function credit(s,amount,label,now){fail(Number.isSafeInteger(amount)&&s.balance+amount>=0,'Not enough coins.');s.balance+=amount;s.transactions.unshift({label,amount,time:now.toISOString()});s.transactions=s.transactions.slice(0,100);}
function profile(value,id){return {id,name:text(value.name,24,'Nickname'),gender:['Male','Female'].includes(value.gender)?value.gender:'Male',birthday:text(value.birthday,10,'Birthday'),country:text(value.country,60,'Country'),signature:typeof value.signature==='string'?value.signature.slice(0,200):'',avatar:media(value.avatar),registered:true};}
function media(value){if(typeof value!=='string')return '🧑';fail(value.length<=1500,'Upload photos before saving.','invalid-argument');fail(!value.startsWith('data:'),'Upload photos before saving.','invalid-argument');if(value.startsWith('http'))fail(value.startsWith('https://firebasestorage.googleapis.com/')||value.startsWith('https://storage.googleapis.com/')||value.startsWith('http://127.0.0.1:9199/')||value.startsWith('http://10.0.2.2:9199/'),'Unsupported image host.','invalid-argument');return value;}
function expireItems(s,now){const expiry=s.entitlements||{};for(const [id,at]of Object.entries(expiry)){if(Date.parse(at)<=now.getTime()){s.inventory=s.inventory.filter(i=>i!==id);for(const [category,value]of Object.entries(s.equipped))if(value===id)delete s.equipped[category];delete expiry[id];}}s.entitlements=expiry;}
function applyPrivate(s,type,p,now,{demoCredits=false}={}){
  expireItems(s,now);const d=s.activityData,today=day(now);
  switch(type){
    case 'settings':if(typeof p.giftNotice==='boolean')s.giftNotice=p.giftNotice;if(typeof p.relationshipDisplay==='boolean')s.relationshipDisplay=p.relationshipDisplay;if(p.language!==undefined){fail(['English','বাংলা','العربية','हिन्दी','اردو','Türkçe'].includes(p.language),'Unsupported language.');s.language=p.language;}break;
    case 'buy':{const item=shop[p.id];fail(item,'Choose a valid item.','invalid-argument');fail(!s.inventory.includes(p.id),'Item already owned.');credit(s,-item[0],`Purchased ${item[2]}`,now);s.inventory.push(p.id);delete s.entitlements[p.id];break;}
    case 'equip':{const item=shop[p.id];fail(item&&s.inventory.includes(p.id),'Purchase this item first.');s.equipped[item[1]]=p.id;break;}
    case 'membership':{const level=integer(p.level,1,8);fail(['VIP','SVIP'].includes(p.membership),'Invalid membership.');fail(d[p.membership]!==String(level),'This membership is already active.');credit(s,-level*10000,`${p.membership}${level} membership`,now);d[p.membership]=String(level);break;}
    case 'demoCoins':fail(demoCredits,'Demo recharge is disabled. Verified payment integration is required.','permission-denied');integer(p.amount,1,10000000);fail([25000,50000,250000,100000,500000,1000000,3000000,5000000,10000000].includes(p.amount),'Choose a package.');credit(s,p.amount,'Demo recharge',now);break;
    case 'welcome':fail(d.newcomer!=='claimed','Welcome pack already claimed.');d.newcomer='claimed';for(const id of ['wings','bubble'])if(!s.inventory.includes(id))s.inventory.push(id);break;
    case 'checkIn':{fail(s.lastCheckIn!==today,'Already signed in today.');const yesterday=day(new Date(now.getTime()-86400000));const streak=s.lastCheckIn===yesterday?s.checkInDays%7+1:1;s.lastCheckIn=today;s.checkInDays=streak;if(streak===2||streak===7)credit(s,streak===2?1000:5000,`Daily sign-in · day ${streak}`,now);const reward={1:'crown',3:'bubble',4:'wings',5:'rainbow',6:'phoenix'}[streak];if(reward&&!s.inventory.includes(reward)){s.inventory.push(reward);s.entitlements[reward]=new Date(now.getTime()+[0,1,0,3,3,7,7][streak]*86400000).toISOString();}break;}
    case 'quest':{const key=`${today}:${p.id}`;fail(!s.quests.includes(key),'Reward already claimed.');const value=Number(d[`quest:${p.id}:${today}`]||0);const targets={visit:1,post:1,like:5,mic:15,game:3,pk:1,speaker:1,gift:10000};fail(targets[p.id]&&value>=targets[p.id],'Complete the quest first.');credit(s,p.id==='gift'?500:['mic','pk'].includes(p.id)?200:100,'Quest reward',now);s.quests.push(key);s.quests=s.quests.slice(-100);break;}
    case 'activity':{
      const key=text(p.key,80),value=typeof p.value==='string'?p.value:'';fail(value.length<=12000,'Saved activity is too large.','invalid-argument');
      if(key==='World Speaker'){text(value,100);d.speakerDate=today;d[`quest:speaker:${today}`]='1';}
      else if(key==='Local Games'){fail(!d.lastGameAt||now.getTime()-Date.parse(d.lastGameAt)>=1000,'Please wait for the current round.');d.lastGameAt=now.toISOString();const n=Math.min(3,Number(d[`games:${today}`]||0)+1);d[`games:${today}`]=String(n);d[`quest:game:${today}`]=String(n);}
      else fail(['Practice Games','relation.Best Friend','relation.Sister','relation.Brother','Feedback','pk.session','Room PK','Gift Custom Badge','WEEKLY LUCKY GIFT STAR'].includes(key),'Unsupported activity.','permission-denied');
      d[key]=value;break;
    }
    case 'farm':applyFarm(s,p,now);break;
    default:throw new DomainError('Unsupported account command.','invalid-argument');
  }
  return s;
}
const crops={wheat:[60,5,12],carrot:[120,10,24],corn:[180,15,36],strawberry:[240,25,60]};
function applyFarm(s,p,now){
  const f=s.activityData['farm.v1']?JSON.parse(s.activityData['farm.v1']):{coins:0,plots:3,harvests:0,seeds:{wheat:3},storage:{},growing:{},awardDay:'',stealDay:''};
  const crop=p.crop||'wheat',c=crops[crop],plot=p.plot??0,today=day(now);
  switch(p.action){
    case 'plant':integer(plot,0,f.plots-1);fail(!f.growing[plot],'Plot is planted.');fail(c&&f.seeds[crop]>0,'Get seeds in the Shop.');f.seeds[crop]--;f.growing[plot]=`${crop}:${now.getTime()+c[0]*1000}`;break;
    case 'harvest':{integer(plot,0,f.plots-1);fail(f.growing[plot],'Plant first.');const [id,time]=f.growing[plot].split(':');fail(now.getTime()>=Number(time),'Crop is still growing.');delete f.growing[plot];f.storage[id]=(f.storage[id]||0)+1;f.harvests++;const n=Math.min(3,Number(s.activityData[`games:${today}`]||0)+1);s.activityData[`games:${today}`]=String(n);s.activityData[`quest:game:${today}`]=String(n);break;}
    case 'buy':fail(c,'Invalid crop.');fail(f.coins>=c[1],'Not enough farm coins.');f.coins-=c[1];f.seeds[crop]=(f.seeds[crop]||0)+1;break;
    case 'sell':fail(c&&f.storage[crop]>0,'No crops to sell.');f.coins+=f.storage[crop]*c[2];f.storage[crop]=0;break;
    case 'expand':fail(f.plots<9&&f.coins>=(f.plots-2)*30,'Not enough coins or all plots unlocked.');f.coins-=(f.plots-2)*30;f.plots++;break;
    case 'award':fail(f.awardDay!==today,'Already collected.');f.seeds.wheat=(f.seeds.wheat||0)+3;f.awardDay=today;break;
    case 'steal':fail(f.stealDay!==today,'Already visited today.');f.storage.wheat=(f.storage.wheat||0)+1;f.stealDay=today;break;
    case 'order':fail(f.storage.wheat>=3,'Order needs 3 Wheat.');f.storage.wheat-=3;f.coins+=45;break;
    default:throw new DomainError('Unknown farm action.');
  }
  s.activityData['farm.v1']=JSON.stringify(f);
}
module.exports={DomainError,fail,text,integer,day,initialAccount,credit,profile,media,shop,gifts,applyPrivate,expireItems};
