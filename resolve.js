// node resolve.js : refait urls.json (id TCGdex -> chemin Cardmarket) via les redirections de prices.pokemontcg.io. Cardmarket ne suit pas de regle fixe (V1/V2, codes NG/N1...), donc on ne devine pas.
const fs=require('fs');const SETS=['base1','base2','base3','base5','neo1','neo2','neo3','neo4','basep'];
const urls=fs.existsSync('urls.json')?require('./urls.json'):{};
(async()=>{const ids=(await Promise.all(SETS.map(s=>fetch('https://api.tcgdex.net/v2/en/sets/'+s).then(r=>r.json())))).flatMap(s=>s.cards.map(c=>c.id));
const todo=ids.filter(id=>!urls[id]);let i=0;
await Promise.all(Array.from({length:6},async()=>{while(i<todo.length){const id=todo[i++];
 for(let t=0;t<3&&!urls[id];t++){const r=await fetch('https://prices.pokemontcg.io/cardmarket/'+id,{redirect:'manual'}).catch(()=>null);
  const loc=r?.headers.get('location');if(loc&&loc.includes('/Products/Singles/'))urls[id]=loc.split('/Products/Singles/')[1].split('?')[0];else await new Promise(s=>setTimeout(s,1500));}}}));
fs.writeFileSync('urls.json',JSON.stringify(urls));const miss=ids.filter(id=>!urls[id]);
console.log('total',ids.length,'trouvées',ids.length-miss.length,'manquantes',miss.length,miss.join(' '));})();
