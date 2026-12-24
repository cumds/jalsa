// خلفية الشاشة الرئيسية: Mesh Gradient من Paper Shaders (Apache-2.0، شوف vendor/paper-shaders)
// التدرّج الثابت موجود في CSS على ‎#homeBg، وهذا الملف يركّب الحركة فوقه إذا الجهاز يدعمها.
import {ShaderMount} from './vendor/paper-shaders/shader-mount.js';
import {meshGradientFragmentShader} from './vendor/paper-shaders/shaders/mesh-gradient.js';
import {defaultObjectSizing as size,ShaderFitOptions} from './vendor/paper-shaders/shader-sizing.js';
import {getShaderColorFromString} from './vendor/paper-shaders/get-shader-color-from-string.js';

const SPEED=0.2, MIN_PIXEL_RATIO=1, MAX_PIXEL_COUNT=200000;
// ألوان الجلسة نفسها، والشفافية تخلي الذهبي والأحمر هاديين عشان النص يبقى واضح
const COLORS={
  dark:[['--bg',1],['--gold',.2],['--card2',1],['--red',.2]],
  light:[['--bg',1],['--gold',.1],['--card',1],['--red',.06]]
};

const root=document.documentElement, box=document.getElementById('homeBg'),
  home=document.getElementById('s-home'), splash=document.getElementById('splash'),
  still=matchMedia('(prefers-reduced-motion: reduce)');
let mount=null, supported=true;

function colors(){
  const css=getComputedStyle(root);
  return COLORS[root.dataset.theme==='light'?'light':'dark'].map(([name,alpha])=>{
    const [r,g,b]=getShaderColorFromString(css.getPropertyValue(name).trim());
    return [r,g,b,alpha]});
}
// القيم الافتراضية من mesh-gradient.tsx (defaultPreset)، ما تغيّر إلا الألوان والسرعة
function uniforms(){
  const c=colors();
  return {u_colors:c,u_colorsCount:c.length,u_distortion:.8,u_swirl:.1,u_grainMixer:0,u_grainOverlay:0,
    u_fit:ShaderFitOptions[size.fit],u_rotation:size.rotation,u_scale:size.scale,u_offsetX:size.offsetX,u_offsetY:size.offsetY,
    u_originX:size.originX,u_originY:size.originY,u_worldWidth:size.worldWidth,u_worldHeight:size.worldHeight};
}
function stop(){const m=mount;mount=null;box.classList.remove('live');if(m)m.dispose()}
function start(){
  try{
    const m=new ShaderMount(box,meshGradientFragmentShader,uniforms(),undefined,0,0,MIN_PIXEL_RATIO,MAX_PIXEL_COUNT);
    m.canvasElement.addEventListener('webglcontextlost',()=>{if(mount===m)stop()});
    mount=m;box.classList.add('live');
  }catch(e){supported=false;box.replaceChildren()} // ما فيه WebGL2: يبقى التدرّج الثابت
}
function sync(){
  if(still.matches){stop();return}
  const onHome=home.classList.contains('on');
  if(!mount&&supported&&onHome)start();
  if(mount)mount.setSpeed(onHome&&(!splash||splash.classList.contains('bye'))?SPEED:0);
}

const watch=(el,attr,fn)=>new MutationObserver(fn).observe(el,{attributes:true,attributeFilter:[attr]});
watch(home,'class',sync);
if(splash)watch(splash,'class',sync);
watch(root,'data-theme',()=>{if(mount)mount.setUniforms({u_colors:colors()})});
still.addEventListener('change',sync);
sync();
