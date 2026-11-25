// Uses real emulator Auth tokens and security rules, with no admin bypass.
const {initializeApp,deleteApp} = require('firebase/app');
const {getAuth,connectAuthEmulator,createUserWithEmailAndPassword,signInWithEmailAndPassword,signOut} = require('firebase/auth');
const {getFirestore,connectFirestoreEmulator,doc,setDoc,getDoc,serverTimestamp} = require('firebase/firestore');
(async()=>{
 const app=initializeApp({apiKey:'demo-api-key',projectId:'demo-wanderly',appId:'1:1234567890:web:demo'});
 const auth=getAuth(app);connectAuthEmulator(auth,'http://127.0.0.1:9099',{disableWarnings:true});
 const db=getFirestore(app);connectFirestoreEmulator(db,'127.0.0.1',8080);
 for(const [name,email,style] of [['Rowaida','rowaida@example.com','City breaks'],['Nour','nour@example.com','Nature and hiking']]){
  let c;
  try {c=await createUserWithEmailAndPassword(auth,email,'Wanderly123');}
  catch(e){if(e.code!=='auth/email-already-in-use')throw e;c=await signInWithEmailAndPassword(auth,email,'Wanderly123');}
  const profile=doc(db,'users',c.user.uid);
  if(!(await getDoc(profile)).exists()) await setDoc(profile,{userId:c.user.uid,name,email,phone:'01012345678',travelStyle:style,createdAt:serverTimestamp()});
  console.log(`${name}: ${email} / Wanderly123`);
  await signOut(auth);
 }
 await deleteApp(app);
})().catch(e=>{console.error(e);process.exitCode=1;});
