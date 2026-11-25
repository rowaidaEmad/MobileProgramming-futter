const fs = require('node:fs');
const path = require('node:path');
const {initializeTestEnvironment, assertSucceeds, assertFails} = require('@firebase/rules-unit-testing');
const {doc, setDoc, getDoc, updateDoc, deleteDoc, serverTimestamp} = require('firebase/firestore');
const {ref, set, get} = require('firebase/database');
(async () => {
 const env = await initializeTestEnvironment({
  projectId: 'demo-wanderly',
  firestore: {host: '127.0.0.1', port: 8080, rules: fs.readFileSync(path.join(__dirname,'../firestore.rules'),'utf8')},
  database: {host: '127.0.0.1', port: 9000, rules: fs.readFileSync(path.join(__dirname,'../database.rules.json'),'utf8')},
 });
 const runId = Date.now().toString();
 let count = 0;
 async function check(label, promise) { await promise; console.log('PASS: '+label); count++; }
 try {
  const alice = env.authenticatedContext('alice');
  const bob = env.authenticatedContext('bob');
  const third = env.authenticatedContext('charlie');
  const guest = env.unauthenticatedContext();
  const profile = {userId:'alice',name:'Alice',email:'alice@example.com',phone:'0100',travelStyle:'City breaks',createdAt:serverTimestamp()};
  await check('own profile can be created',assertSucceeds(setDoc(doc(alice.firestore(),'users/alice'),profile)));
  await check('another traveler can read profiles',assertSucceeds(getDoc(doc(bob.firestore(),'users/alice'))));
  await check('traveler B cannot edit traveler A profile',assertFails(setDoc(doc(bob.firestore(),'users/alice'),profile)));
  await check('cannot spoof profile userId',assertFails(setDoc(doc(alice.firestore(),'users/alice'),{...profile,userId:'bob'})));
  await check('empty name rejected',assertFails(setDoc(doc(alice.firestore(),'users/alice'),{...profile,name:''})));
  await check('long name rejected',assertFails(setDoc(doc(alice.firestore(),'users/alice'),{...profile,name:'x'.repeat(81)})));
  await check('profile deletes rejected',assertFails(deleteDoc(doc(alice.firestore(),'users/alice'))));
  await check('unauthenticated profile reads rejected',assertFails(getDoc(doc(guest.firestore(),'users/alice'))));
  const m = {from:'alice',text:'Hello Bob',sentAt:serverTimestamp()};
  await check('participant can send message',assertSucceeds(setDoc(doc(alice.firestore(),`chats/alice_bob/messages/${runId}_hello`),m)));
  await check('peer can read message',assertSucceeds(getDoc(doc(bob.firestore(),`chats/alice_bob/messages/${runId}_hello`))));
  await check('third traveler cannot read chat',assertFails(getDoc(doc(third.firestore(),`chats/alice_bob/messages/${runId}_hello`))));
  await check('third traveler cannot create message',assertFails(setDoc(doc(third.firestore(),`chats/alice_bob/messages/${runId}_intruder`),{...m,from:'charlie'})));
  await check('sender spoof rejected',assertFails(setDoc(doc(bob.firestore(),`chats/alice_bob/messages/${runId}_spoof`),m)));
  await check('empty message rejected',assertFails(setDoc(doc(alice.firestore(),`chats/alice_bob/messages/${runId}_empty`),{...m,text:''})));
  await check('501 characters rejected',assertFails(setDoc(doc(alice.firestore(),`chats/alice_bob/messages/${runId}_long`),{...m,text:'x'.repeat(501)})));
  await check('500 characters accepted',assertSucceeds(setDoc(doc(alice.firestore(),`chats/alice_bob/messages/${runId}_boundary`),{...m,text:'x'.repeat(500)})));
  await check('non-server timestamp rejected',assertFails(setDoc(doc(alice.firestore(),`chats/alice_bob/messages/${runId}_fake`),{...m,sentAt:new Date(2000,0,1)})));
  await check('message updates rejected',assertFails(updateDoc(doc(alice.firestore(),`chats/alice_bob/messages/${runId}_hello`),{text:'Edited'})));
  await check('message deletes rejected',assertFails(deleteDoc(doc(alice.firestore(),`chats/alice_bob/messages/${runId}_hello`))));
  await check('own presence accepted',assertSucceeds(set(ref(alice.database(),'status/alice'),{state:'online',lastSeen:Date.now()})));
  await check('peer can read presence',assertSucceeds(get(ref(bob.database(),'status/alice'))));
  await check('peer cannot write another presence',assertFails(set(ref(bob.database(),'status/alice'),{state:'offline',lastSeen:Date.now()})));
  await check('invalid presence state rejected',assertFails(set(ref(alice.database(),'status/alice'),{state:'invalid',lastSeen:Date.now()})));
  await check('non-numeric lastSeen rejected',assertFails(set(ref(alice.database(),'status/alice'),{state:'online',lastSeen:'yesterday'})));
  await check('unauthenticated status reads rejected',assertFails(get(ref(guest.database(),'status/alice'))));
  console.log(`Passed ${count} security rule checks.`);
 } finally { await env.cleanup(); }
})().catch(e => { console.error(e); process.exitCode=1; });
