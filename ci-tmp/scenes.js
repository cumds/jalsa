// يجهّز كل شاشة من شاشات المتجر بحالة ثابتة. name تجي من الاختبار.
const L = LANG==='ar';
const P = L ? ['سعود','نورة','فهد','ريم','خالد'] : ['Saud','Noura','Fahad','Reem','Khaled'];
const el = i => document.getElementById(i);
const sp = el('splash'); if (sp) sp.remove();
soundOn = false;
if (theme !== 'dark') { theme='dark'; applyTheme(); }
players = P.slice(); savePlayers();
const S = {
  home(){ go('s-home'); if (document.activeElement) document.activeElement.blur(); },
  modes(){ go('s-modes'); },
  spy(){ spyCount=1; const k=L?'أكلات':'Food', C=catsAll();
    round={cat:k,list:C[k],word:C[k][0],spies:[2],order:[2,0,1,3,4],idx:0,votes:[]};
    el('reveal').onclick(); el('flipCard').classList.add('open'); round.seen=true; el('hideWord').disabled=false; },
  taboo(){ teamGame='taboo'; teams=[[P[0],P[2]],[P[1],P[3]]];
    match={pts:[4,3],team:0,turns:2,ptr:[1,1],deck:[],qn:0,turnPts:2,got:2,player:P[2]};
    const w=L?'كبسة':'Kabsa'; match.deck=[TABOO.find(c=>c[0]===w)];
    el('pFoul').style.display='block'; nextCard(); go('s-play'); playTimer.left=42; playTimer.draw(); },
  draw(){ draw={order:P.slice(),i:0,pts:{},deck:[],drawer:P[0],word:DRAW[1]};
    pen=PENS[0]; renderPens(); go('s-draw'); sizePad(); drawTimer.left=47; drawTimer.draw();
    const r=el('pad').getBoundingClientRect(), k=r.width/340, oy=(r.height-300*k)/2;
    const X=x=>x*k, Y=y=>oy+y*k;
    const line=(c,pts)=>{pctx.strokeStyle=c;pctx.lineWidth=6;pctx.beginPath();pts.forEach(([x,y],i)=>i?pctx.lineTo(X(x),Y(y)):pctx.moveTo(X(x),Y(y)));pctx.stroke()};
    const curve=(c,a)=>{pctx.strokeStyle=c;pctx.lineWidth=6;pctx.beginPath();pctx.moveTo(X(a[0]),Y(a[1]));pctx.quadraticCurveTo(X(a[2]),Y(a[3]),X(a[4]),Y(a[5]));pctx.stroke()};
    const [K,R,G,B,O]=PENS;
    curve(O,[8,262,90,240,172,258]); curve(O,[172,258,250,276,332,254]);
    line(K,[[42,248],[70,150],[128,112],[186,148],[218,252]]); curve(K,[70,150,128,170,186,148]);
    line(K,[[128,112],[127,86]]); line(R,[[128,88],[152,95],[129,104]]);
    curve(K,[128,166,104,205,100,254]); curve(K,[128,166,154,205,160,254]);
    line(R,[[58,196],[70,186],[80,198],[92,188]]); line(R,[[172,188],[182,198],[192,186],[202,198]]);
    curve(K,[282,256,268,200,280,140]); curve(K,[294,256,282,200,288,140]);
    [[238,128,262,112],[236,164,258,132],[330,130,306,110],[330,168,310,132],[284,96,276,116]].forEach(([x,y,cx,cy])=>curve(G,[284,140,cx,cy,x,y]));
    pctx.strokeStyle=O;pctx.lineWidth=6;pctx.beginPath();pctx.arc(X(48),Y(58),22*k,0,7);pctx.stroke();
    for(let i=0;i<8;i++){const a=i*Math.PI/4+.2;line(O,[[48+31*Math.cos(a),58+31*Math.sin(a)],[48+43*Math.cos(a),58+43*Math.sin(a)]])}
    line(R,[[238,240],[244,222],[250,234],[256,216],[264,240]]); line(K,[[232,246],[270,242]]); },
  wheel(){ wheelQ=WHEEL_QS[0]; wAngle=-2.9; spinning=false; el('toWheel').onclick(); drawWheel();
    const n=players.length,seg=Math.PI*2/n,i=Math.floor((((-wAngle)%(Math.PI*2))+Math.PI*2)%(Math.PI*2)/seg)%n;
    el('wheelRes').textContent=players[i]+(L?'! ☕ صبّ لنا':'! ☕'); },
  mq(){ mqSel=[P[0],P[1]]; mqStarter=0; mqStart(); [0,9,13,17,23,19,1,12,2].forEach(mqTap); },
  async card(){ tally={}; [7,5,4,2,1].forEach((v,i)=>tally[P[i]]=v); await el('toCard').onclick(); go('s-card'); }
};
await S[name](); window.scrollTo(0,0);
await document.fonts.ready;
return JSON.stringify({name,cur:current,h:document.documentElement.scrollHeight,ih:innerHeight,w:innerWidth,sw:document.documentElement.scrollWidth});
