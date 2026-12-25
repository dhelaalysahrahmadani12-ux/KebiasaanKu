// Optional paid deployment: generic daily reminder, no habit name in push.
const {onSchedule}=require('firebase-functions/v2/scheduler');
const {initializeApp}=require('firebase-admin/app');
const {getFirestore,FieldValue}=require('firebase-admin/firestore');
const {getMessaging}=require('firebase-admin/messaging');
initializeApp();
exports.dailyReminder=onSchedule({schedule:'every 1 minutes',timeZone:'UTC',maxInstances:1},async()=>{
  const db=getFirestore(), now=Date.now();
  const records=await db.collectionGroup('records').get();
  for(const doc of records.docs){
    const r=doc.data(), user=doc.ref.parent.parent;
    if(!user||user.parent.id!=='users'||r.type!=='habit'||r.deleted)continue;
    const h=r.data;
    const local=new Date(now+(Number.isFinite(h.offsetMinutes)?h.offsetMinutes:480)*60000).toISOString();
    const day=local.slice(0,10);
    if(h.reminder!==local.slice(11,16))continue;
    const log=await user.collection('records').doc('l_'+r.id+'_'+day).get();
    if(log.exists&&log.data().data.done===true)continue;
    const devices=await user.collection('devices').where('enabled','==',true).get();
    if(devices.empty)continue;
    const marker=user.collection('reminder_dispatches').doc(r.id+'_'+day);
    const fresh=await db.runTransaction(async tx=>{
      if((await tx.get(marker)).exists)return false;
      tx.set(marker,{sentAt:FieldValue.serverTimestamp()});return true;
    });
    if(!fresh)continue;
    for(let i=0;i<devices.docs.length;i+=500){
      const group=devices.docs.slice(i,i+500);
      const sent=await getMessaging().sendEachForMulticast({
        tokens:group.map(d=>d.data().token),
        notification:{title:'KebiasaanKu',body:'Yuk, centang kebiasaanmu hari ini!'},
        data:{type:'habit_reminder'},
      });
      await Promise.all(sent.responses.map((res,j)=>res.error?.code==='messaging/registration-token-not-registered'?group[j].ref.delete():Promise.resolve()));
    }
  }
});
