// node fix.js urls.json : a lancer apres resolve.js. Necessite products_singles_6.json (https://downloads.s3.cardmarket.com/productCatalog/productList/products_singles_6.json).
// Set de Base : Cardmarket a 2 produits par carte (illimité + shadowless, anglais seulement). pokemontcg.io renvoie parfois le shadowless.
// TCGdex donne l'idProduct de la version illimitée ; le V Cardmarket = rang de l'idProduct parmi les produits du même nom (vérifié sur Ectoplasma Fossile et Dracaufeu).
const fs=require('fs');const P=JSON.parse(fs.readFileSync('products_singles_6.json')).products;const U=JSON.parse(fs.readFileSync(process.argv[2]));
(async()=>{const set=await fetch('https://api.tcgdex.net/v2/fr/sets/base1').then(r=>r.json());let n=0;
for(const {id} of set.cards){const c=await fetch('https://api.tcgdex.net/v2/fr/cards/'+id).then(r=>r.json());
 const v=(c.variants_detailed||[]).find(v=>v.pricing?.cardmarket&&!/sans ombre/i.test(v.subtype||'')&&!(v.stamp||[]).length)||(c.variants_detailed||[]).find(v=>v.pricing?.cardmarket);
 const idp=v?.pricing.cardmarket.idProduct;const p=P.find(x=>x.idProduct===idp);if(!p||!U[id])continue;
 const meme=P.filter(x=>x.idExpansion===p.idExpansion&&x.name===p.name).map(x=>x.idProduct).sort((a,b)=>a-b);
 const voulu=meme.length>1?'-V'+(meme.indexOf(idp)+1)+'-':'-';const neu=U[id].replace(/(-V\d+)?-(BS\d+)$/,voulu+'$2');
 if(neu!==U[id]){console.log(id,U[id],'->',neu);U[id]=neu;n++}}
fs.writeFileSync(process.argv[2],JSON.stringify(U));console.log('corrigées',n);})();
