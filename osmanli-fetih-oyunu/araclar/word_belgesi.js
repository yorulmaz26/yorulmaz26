// Kullanım: node araclar/word_belgesi.js . belgeler/Sorular_ve_Ansiklopedi.docx  (npm "docx" paketi gerekir)
const vm=require("vm"),fs=require("fs"),path=require("path");
const D=require("docx");
const {Document,Packer,Paragraph,TextRun,HeadingLevel,AlignmentType,TableOfContents,PageBreak,Footer,PageNumber,ExternalHyperlink,LevelFormat,BorderStyle}=D;
const root=process.argv[2], out=process.argv[3];
const c={window:{}};vm.createContext(c);
["data/stages.js","data/ansiklopedi.js"].forEach(f=>vm.runInContext(fs.readFileSync(path.join(root,f),"utf8"),c));
const S=c.window.STAGES, E=c.window.ENCYCLOPEDIA, A=c.window.ASSESS||[];
const F="Calibri";
const isAssess=(y,q)=>A.some(r=>r[0]===y&&q.q.indexOf(r[1])===0&&q.choices);
const P=(runs,o={})=>new Paragraph({children:(Array.isArray(runs)?runs:[runs]).map(r=>typeof r==="string"?new TextRun(r):r),...o});
const lab=(l,v,o={})=>P([new TextRun({text:l+": ",bold:true,color:"7A1F1F"}),new TextRun({text:v,...o})],{spacing:{after:40},indent:{left:360}});
const link=(u)=>new Paragraph({indent:{left:360},spacing:{after:40},children:[new TextRun({text:"Kaynak: ",bold:true,color:"7A1F1F"}),new ExternalHyperlink({link:u,children:[new TextRun({text:u,style:"Hyperlink",size:18})]})]});
const check=()=>P(new TextRun({text:"☐ Doğru    ☐ Düzeltilmeli    Not: ……………………………………………",color:"888888",size:18}),{indent:{left:360},spacing:{after:200}});
const TYPE={map:"Harita sorusu",order:"Sıralama sorusu"};
const body=[];
body.push(P(new TextRun({text:"Kuruluştan Fethe",bold:true,size:56,color:"7A1F1F"}),{alignment:AlignmentType.CENTER,spacing:{before:2400,after:200}}));
body.push(P(new TextRun({text:"Osmanlı Fetih Oyunu (1299–1453)",size:32}),{alignment:AlignmentType.CENTER,spacing:{after:600}}));
body.push(P(new TextRun({text:"Soru Havuzu ve Ansiklopedi Metinleri",bold:true,size:36}),{alignment:AlignmentType.CENTER,spacing:{after:1200}}));
const nq=S.reduce((n,s)=>n+(s.questions||[]).length,0);
const nm=S.reduce((n,s)=>n+(s.questions||[]).filter(q=>q.type==="map").length,0);
const no=S.reduce((n,s)=>n+(s.questions||[]).filter(q=>q.type==="order").length,0);
body.push(P(`${S.length} durak · ${nq} soru (${nq-nm-no} yazılı/şıklı, ${nm} harita, ${no} sıralama) · ${E.length} ansiklopedi maddesi`,{alignment:AlignmentType.CENTER,spacing:{after:200}}));
body.push(P(new TextRun({text:"Bu belge öğretmen kontrolü için hazırlanmıştır. Her sorunun altındaki kutuyu işaretleyerek düzeltilmesi gerekenleri not edebilirsiniz.",italics:true}),{alignment:AlignmentType.CENTER}));
body.push(P(new PageBreak()));
body.push(P(new TextRun({text:"İçindekiler",bold:true,size:32,font:F}),{spacing:{after:200}}));
body.push(P(new TextRun({text:"1. Soru Havuzu",bold:true}),{spacing:{after:60}}));
S.forEach(s=>{const q=s.questions||[];if(q.length)body.push(P(`${s.year} – ${s.place}  (${q.length} soru)`,{indent:{left:360},spacing:{after:20}}));});
body.push(P(new TextRun({text:"2. Ansiklopedi Metinleri",bold:true}),{spacing:{before:200,after:60}}));
["Kişiler","Savaşlar","Devletler ve Beylikler","Şehirler"].forEach((t,i)=>{const k=["kisi","savas","devlet","sehir"][i];body.push(P(`${t}  (${E.filter(e=>e.cat===k).length} madde)`,{indent:{left:360},spacing:{after:20}}));});
body.push(P(new PageBreak()));
// Bölüm 1
body.push(new Paragraph({heading:HeadingLevel.HEADING_1,children:[new TextRun("1. Soru Havuzu")]}));
body.push(P("Oyun her durakta bu havuzdan karışık sırayla soru seçer. “Kabul edilen yazımlar”, öğrencinin cevabı yazarak verdiği Zor modda doğru sayılan anahtar kelimelerdir (büyük/küçük harf ve Türkçe karakter farkı önemsenmez). “Yanlış şıklar”, Kolay modda doğru cevabın yanında gösterilen seçeneklerdir. ★ işaretli sorular Ön Test / Son Testte de sorulur.",{spacing:{after:200}}));
let n=0;
S.forEach(s=>{
  const qs=s.questions||[]; if(!qs.length) return;
  body.push(new Paragraph({heading:HeadingLevel.HEADING_2,children:[new TextRun(`${s.year} – ${s.place}`)]}));
  if(s.ruler) body.push(P(new TextRun({text:"Hükümdar: "+s.ruler,italics:true,color:"555555"}),{spacing:{after:80}}));
  if(s.info) body.push(P(new TextRun({text:s.info,italics:true,color:"555555"}),{spacing:{after:160}}));
  qs.forEach(q=>{
    n++;
    const tag=TYPE[q.type]?` [${TYPE[q.type]}]`:"";
    body.push(P([new TextRun({text:`${n}. `,bold:true}),new TextRun({text:q.q,bold:true}),new TextRun({text:tag,color:"1F4E79",bold:true}),new TextRun({text:isAssess(s.year,q)?"  ★":"",color:"B8860B",bold:true})],{spacing:{before:120,after:60},keepNext:true}));
    if(q.type==="order"){
      body.push(lab("Doğru sıra",q.items.slice().sort((a,b)=>a.y-b.y).map((it,i)=>`${i+1}) ${it.t} (${it.y})`).join("   ")));
    } else if(q.type==="map"){
      body.push(lab("Doğru cevap",q.a||""));
      body.push(lab("Haritadaki yer",`x=${q.at.x}, y=${q.at.y} (kabul yarıçapı ${q.r} piksel)`,{color:"555555"}));
    } else {
      body.push(lab("Doğru cevap",q.a||(q.answers||[])[0]||""));
      if(q.answers&&q.answers.length) body.push(lab("Kabul edilen yazımlar",q.answers.join(", "),{color:"555555"}));
      if(q.choices&&q.choices.length) body.push(lab("Yanlış şıklar",q.choices.join(" · ")));
    }
    if(q.why) body.push(lab("Açıklama",q.why));
    if(q.src) body.push(link(q.src));
    body.push(check());
  });
});
// Bölüm 2
body.push(P(new PageBreak()));
body.push(new Paragraph({heading:HeadingLevel.HEADING_1,children:[new TextRun("2. Ansiklopedi Metinleri")]}));
body.push(P("Oyundaki Ansiklopedi ekranında görünen maddelerdir. Kaynak: TDV İslâm Ansiklopedisi.",{spacing:{after:200}}));
const CATS=[["kisi","Kişiler"],["savas","Savaşlar"],["devlet","Devletler ve Beylikler"],["sehir","Şehirler"]];
CATS.forEach(([k,t])=>{
  const l=E.filter(e=>e.cat===k).sort((a,b)=>(a.stage||0)-(b.stage||0)||a.name.localeCompare(b.name,"tr"));
  if(!l.length) return;
  body.push(new Paragraph({heading:HeadingLevel.HEADING_2,children:[new TextRun(`${t} (${l.length})`)]}));
  l.forEach(e=>{
    body.push(P([new TextRun({text:e.name,bold:true,size:24}),new TextRun({text:e.years?"  ("+e.years+")":"",color:"555555"})],{spacing:{before:160,after:40},keepNext:true}));
    if(e.stage) body.push(P(new TextRun({text:"Oyundaki durak: "+e.stage,italics:true,color:"555555",size:18}),{spacing:{after:40},indent:{left:360}}));
    body.push(P(e.text,{spacing:{after:40},indent:{left:360},alignment:AlignmentType.JUSTIFIED}));
    if(e.src) body.push(link(e.src));
    body.push(check());
  });
});
const doc=new Document({
  creator:"Kuruluştan Fethe",title:"Soru Havuzu ve Ansiklopedi",
  
  styles:{default:{document:{run:{font:F,size:22}},
    heading1:{run:{font:F,size:36,bold:true,color:"7A1F1F"},paragraph:{spacing:{before:240,after:200},keepNext:true}},
    heading2:{run:{font:F,size:28,bold:true,color:"1F4E79"},paragraph:{spacing:{before:320,after:100},keepNext:true,border:{bottom:{style:BorderStyle.SINGLE,size:6,color:"BBBBBB",space:2}}}}}},
  sections:[{properties:{page:{margin:{top:1134,bottom:1134,left:1134,right:1134}}},
    footers:{default:new Footer({children:[new Paragraph({alignment:AlignmentType.CENTER,children:[new TextRun({text:"Kuruluştan Fethe – Soru Havuzu ve Ansiklopedi · ",size:16,color:"888888"}),new TextRun({children:[PageNumber.CURRENT],size:16,color:"888888"})]})]})},
    children:body}]
});
Packer.toBuffer(doc).then(b=>{fs.writeFileSync(out,b);console.log("ok",n)});
