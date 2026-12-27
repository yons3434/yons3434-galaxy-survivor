/* Galaxy Defender — Shift Boost system.
   Run-scoped upgrades, energy meter, keyboard and touch controls. */
(function(){
"use strict";
const BOOST_LEVELS={energy:8,recharge:8,strength:7};
const state={unlocked:false,energy:100,maxEnergy:100,recharge:10,strength:1.3,energyLevel:0,rechargeLevel:0,strengthLevel:0,continuous:false,burstUntil:0,locked:false,lastReleaseAt:-Infinity,lastShiftDownAt:0,shiftHeld:false,lastTick:performance.now(),shakeTimer:null};
const meter=document.getElementById("boostMeter");
const fill=document.getElementById("boostMeterFill");
const value=document.getElementById("boostMeterValue");
const label=document.getElementById("boostMeterLabel");
const clamp=(n,a,b)=>Math.max(a,Math.min(b,n));
const burstActive=()=>performance.now()<state.burstUntil;
const boostActive=()=>state.continuous||burstActive();
const activeMultiplier=()=>burstActive()?state.strength*2:(state.continuous?state.strength:1);
function updateMeter(){
 if(!meter)return;
 const pct=state.maxEnergy>0?clamp(state.energy/state.maxEnergy,0,1):0;
 const absolute=state.energy;
 fill.style.width=(pct*100)+"%";
 meter.style.width=(120+(state.maxEnergy-100)*.9)+"px";
 meter.dataset.state=state.locked||absolute<10?"red":absolute<=20?"orange":absolute<40?"yellow":pct>=.999?"full":"green";
 value.textContent=Math.floor(absolute)+"%";
 label.textContent=state.locked?"BOOST נעול":boostActive()?"BOOST פעיל":"BOOST";
 meter.setAttribute("aria-valuenow",String(Math.floor(absolute)));
 meter.setAttribute("aria-valuemax",String(state.maxEnergy));
 meter.title="אנרגיה: "+Math.floor(absolute)+"% / "+state.maxEnergy+"% · טעינה "+state.recharge+"% לשנייה";
 meter.style.display=state.unlocked&&gameStarted?"flex":"none";
}
function shakeMeter(){
 if(!meter)return;
 meter.classList.remove("boostShake");void meter.offsetWidth;meter.classList.add("boostShake");
 clearTimeout(state.shakeTimer);state.shakeTimer=setTimeout(()=>meter.classList.remove("boostShake"),320);
}
function tryContinuousStart(){
 if(!state.unlocked||!gameRunning)return false;
 if(state.locked||state.energy<=0){shakeMeter();return false;}
 state.continuous=true;state.burstUntil=0;return true;
}
function stopContinuous(){
 if(!state.continuous)return;
 state.continuous=false;
 if(state.energy<10)state.locked=true;
 state.lastReleaseAt=performance.now();
}
function startBurst(){
 if(!state.unlocked||!gameRunning)return false;
 if(state.locked||state.energy<20){shakeMeter();return false;}
 state.energy=Math.max(0,state.energy-20);
 state.continuous=false;
 state.burstUntil=performance.now()+500;
 if(state.energy<10)state.locked=true;
 return true;
}
function tick(){
 const now=performance.now(),dt=clamp((now-state.lastTick)/1000,0,.1);state.lastTick=now;
 if(state.continuous){
   state.energy=Math.max(0,state.energy-20*dt);
   if(state.energy<=0){state.continuous=false;state.locked=true;state.lastReleaseAt=now;}
 }else if(!burstActive()){
   state.energy=Math.min(state.maxEnergy,state.energy+state.recharge*dt);
   if(state.locked&&state.energy>=40)state.locked=false;
 }
 updateMeter();
}
function setRunDefaults(){
 state.unlocked=false;state.energy=100;state.maxEnergy=100;state.recharge=10;state.strength=1.3;
 state.energyLevel=0;state.rechargeLevel=0;state.strengthLevel=0;state.continuous=false;
 state.burstUntil=0;state.locked=false;state.lastReleaseAt=-Infinity;state.shiftHeld=false;state.lastTick=performance.now();
 updateMeter();
}
function applyBoostCard(id){
 if(id==="boostUnlock"){state.unlocked=true;state.energy=state.maxEnergy;showMessage("🚀 BOOST נפתח! החזק Shift כדי להאיץ");}
 else if(id==="boostEnergy"&&state.energyLevel<BOOST_LEVELS.energy){state.energyLevel++;state.maxEnergy=100+25*state.energyLevel;state.energy=Math.min(state.maxEnergy,state.energy+25);showMessage("🔋 אנרגיה מקסימלית: "+state.maxEnergy+"%");}
 else if(id==="boostRecharge"&&state.rechargeLevel<BOOST_LEVELS.recharge){state.rechargeLevel++;state.recharge=10+5*state.rechargeLevel;showMessage("⚡ טעינת אנרגיה: "+state.recharge+"% לשנייה");}
 else if(id==="boostStrength"&&state.strengthLevel<BOOST_LEVELS.strength){state.strengthLevel++;state.strength=1.3+.1*state.strengthLevel;showMessage("🚀 עוצמת BOOST: ×"+state.strength.toFixed(1));}
 updateMeter();
}
const boostCards=[
 {id:"boostUnlock",rarity:"אדיר",rarityClass:"epic",icon:"🚀",title:"BOOST",description:"פותח האצת חללית באמצעות החזקת Shift. כולל מד אנרגיה ויכולת Boost Burst."},
 {id:"boostEnergy",rarity:"אדיר",rarityClass:"epic",icon:"🔋",title:"אנרגיה מקסימלית",description:"מגדיל את קיבולת האנרגיה ב־25%. עד 8 שדרוגים — 300%."},
 {id:"boostRecharge",rarity:"אדיר",rarityClass:"epic",icon:"⚡",title:"טעינת אנרגיה",description:"מגדיל את קצב הטעינה ב־5% לשנייה. עד 8 שדרוגים — 50% לשנייה."},
 {id:"boostStrength",rarity:"אדיר",rarityClass:"epic",icon:"🚀",title:"עוצמת BOOST",description:"מגדיל את מהירות ה־BOOST ב־×0.1. עד 7 שדרוגים — ×2.0."}
];
upgrades.push(...boostCards);
const originalChoose=window.GalaxyLuck.chooseUpgradeChoices;
if(typeof originalChoose==="function"){
 window.GalaxyLuck.chooseUpgradeChoices=function(pool,...args){
  const filtered=pool.filter(card=>{
   if(card.id==="boostUnlock")return !state.unlocked;
   if(card.id==="boostEnergy")return state.unlocked&&state.energyLevel<BOOST_LEVELS.energy;
   if(card.id==="boostRecharge")return state.unlocked&&state.rechargeLevel<BOOST_LEVELS.recharge;
   if(card.id==="boostStrength")return state.unlocked&&state.strengthLevel<BOOST_LEVELS.strength;
   return true;
  });
  return originalChoose.call(this,filtered,...args);
 };
}
const originalApplyUpgrade=applyUpgrade;
applyUpgrade=function(upgrade){
 if(upgrade&&upgrade.id&&upgrade.id.startsWith("boost")){applyBoostCard(upgrade.id);return;}
 return originalApplyUpgrade(upgrade);
};
const originalMoveSpeed=effectiveMoveSpeed;
effectiveMoveSpeed=function(){return originalMoveSpeed()*(state.continuous?state.strength:burstActive()?state.strength*2:1)};
const originalWorldSpeed=worldSpeedMultiplier;
worldSpeedMultiplier=function(){return originalWorldSpeed()*(boostActive()?activeMultiplier():1)};
const originalUpdate=update;
update=function(){if(gameRunning)tick();return originalUpdate()};
function shiftDown(e){
 if(e.code!=="ShiftLeft"&&e.code!=="ShiftRight"&&e.key!=="Shift")return;
 if(e.repeat||state.shiftHeld)return;
 if(!state.unlocked||!gameRunning)return;
 e.preventDefault();state.shiftHeld=true;state.lastShiftDownAt=performance.now();
 if(state.lastReleaseAt>-Infinity&&state.lastShiftDownAt-state.lastReleaseAt<=500){
   state.continuous=false;startBurst();return;
 }
 tryContinuousStart();
}
function shiftUp(e){
 if(e.code!=="ShiftLeft"&&e.code!=="ShiftRight"&&e.key!=="Shift")return;
 if(!state.shiftHeld)return;
 e.preventDefault();state.shiftHeld=false;
 const heldFor=performance.now()-state.lastShiftDownAt;
 if(state.continuous){
   stopContinuous();
   if(heldFor<=180)startBurst();
 }else if(burstActive()){
   state.lastReleaseAt=performance.now();
 }
 updateMeter();
}
document.addEventListener("keydown",shiftDown,true);
document.addEventListener("keyup",shiftUp,true);
window.addEventListener("blur",()=>{state.shiftHeld=false;stopContinuous()});
if(meter){
 meter.addEventListener("pointerdown",e=>{if(e.button!==0)return;e.preventDefault();if(!state.unlocked||!gameRunning)return;meter.setPointerCapture?.(e.pointerId);state.shiftHeld=true;state.lastShiftDownAt=performance.now();if(state.lastReleaseAt>-Infinity&&state.lastShiftDownAt-state.lastReleaseAt<=500){state.continuous=false;startBurst()}else tryContinuousStart();});
 const release=e=>{if(!state.shiftHeld)return;e.preventDefault();state.shiftHeld=false;const heldFor=performance.now()-state.lastShiftDownAt;if(state.continuous){stopContinuous();if(heldFor<=180)startBurst()}updateMeter()};
 ["pointerup","pointercancel","lostpointercapture"].forEach(type=>meter.addEventListener(type,release));
}
const originalStartGame=startGame;
startGame=function(){setRunDefaults();const result=originalStartGame.apply(this,arguments);updateMeter();return result};
const originalReturnToHome=returnToHome;
returnToHome=function(){setRunDefaults();return originalReturnToHome.apply(this,arguments)};
const originalGameOver=gameOver;
gameOver=async function(){state.continuous=false;state.burstUntil=0;updateMeter();return originalGameOver.apply(this,arguments)};
window.GalaxyBoost={getState:()=>({...state}),activate:tryContinuousStart,release:stopContinuous,burst:startBurst};
updateMeter();
})();