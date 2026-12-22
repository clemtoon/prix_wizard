// node cardex/import.mjs          lit cardex/pages/*.html (Chrome : Ctrl+S "Page Web, complète") et envoie tout dans Supabase
// node cardex/import.mjs --liste  écrit cardex/liste.html : les liens des holos/rares à enregistrer
// node cardex/import.mjs --sec    vérifie les pages sans rien envoyer
// Ne contacte jamais Cardmarket. Clés dans cardex/.env : SUPABASE_URL=... et SUPABASE_SECRET_KEY=...
import fs from 'node:fs';
const ici = f => new URL(f, import.meta.url);
const SETS = ['base1', 'base2', 'base3', 'base5'];
const BASE = 'https://www.cardmarket.com/fr/Pokemon/Products/Singles/';

export function lire(html, urls) {
  const url = html.match(/<!-- saved from url=\(\d+\)(\S+) -->/)?.[1];
  if (!url) throw 'adresse introuvable : enregistre avec Chrome ou Edge';
  const u = new URL(url), p = u.searchParams;
  const chemin = decodeURIComponent(u.pathname.split('/Products/Singles/')[1] || '');
  const carte = Object.keys(urls).find(id => urls[id] === chemin);
  if (!carte) throw 'carte inconnue dans urls.json : ' + (chemin || url);
  if (p.get('language') !== '2') throw 'filtre Français absent';
  const ed = p.get('isFirstEd');
  if (ed !== 'Y' && ed !== 'N') throw 'filtre 1re édition (Oui ou Non) absent';

  const blocs = html.split(/(?=<div[^>]*\bid="articleRow\d+")/).slice(1);
  const offres = blocs.map(b => {
    const id = b.match(/id="articleRow(\d+)"/)[1];
    const etat = b.match(/\bcondition-(mt|nm|ex|gd|lp|pl|po)\b/i)?.[1].toUpperCase();
    const prix = b.match(/fw-bold[^>]*>\s*([\d.]+,\d\d)\s*€/)?.[1];
    const vendeur = b.match(/\/Users\/([^"?\/]+)/)?.[1];
    if (!etat || !prix || !vendeur) throw `offre ${id} illisible (état ${etat}, prix ${prix}, vendeur ${vendeur})`;
    return {
      id: +id, carte, ed1: ed === 'Y', etat, vendeur: decodeURIComponent(vendeur),
      prix: +prix.replaceAll('.', '').replace(',', '.'),
      qte: +(b.match(/item-count[^>]*>\s*(\d+)/)?.[1] ?? 1),
      commentaire: b.match(/product-comments[^>]*>\s*(?:<[^\/][^>]*>\s*)*([^<]+)/)?.[1].trim() || null,
    };
  });
  if (!offres.length) throw 'aucune offre trouvée';

  const alertes = [];
  if (+p.get('minCondition') && +p.get('minCondition') < 7) alertes.push('filtre état actif : les états inférieurs manquent');
  if (/<[^>]*id="loadMoreButton"(?![^>]*d-none)[^>]*>/.test(html)) alertes.push('bouton "voir plus" encore là ? offres peut-être incomplètes');
  if (offres.length >= 300) alertes.push('limite de 300 offres atteinte');
  return { carte, ed1: ed === 'Y', offres, alertes };
}

async function liste(urls) {
  const json = f => fetch('https://api.tcgdex.net/v2/' + f).then(r => { if (!r.ok) throw new Error('TCGdex ' + r.status); return r.json(); });
  let html = '<meta charset="utf-8"><title>À enregistrer</title><style>a:visited{color:#999}</style>';
  for (const s of SETS) {
    const set = await json('fr/sets/' + s);
    html += `<h2>${set.name}</h2><ul>`;
    for (const { id } of set.cards) {
      const c = await json('en/cards/' + id);
      if (c.rarity === 'Common' || c.rarity === 'Uncommon') continue;
      const nom = set.cards.find(x => x.id === id).name;
      if (!urls[id]) { console.log('pas de lien Cardmarket :', id, nom); continue; }
      const lien = ed => `<a target="_blank" href="${BASE}${urls[id]}?language=2&isFirstEd=${ed}">${ed === 'Y' ? '1re' : '2e'} éd.</a>`;
      html += `<li>${c.localId} ${nom} : ${lien('Y')} · ${lien('N')}</li>`;
    }
    html += '</ul>';
  }
  fs.writeFileSync(ici('liste.html'), html);
  console.log('cardex/liste.html écrit');
}

async function importer(urls, sec) {
  let env = process.env;
  if (!sec) {
    if (fs.existsSync(ici('.env'))) process.loadEnvFile(ici('.env'));
    if (!env.SUPABASE_URL || !env.SUPABASE_SECRET_KEY) throw new Error('SUPABASE_URL et SUPABASE_SECRET_KEY manquants (cardex/.env)');
  }
  const dir = ici('pages/');
  const fichiers = fs.existsSync(dir) ? fs.readdirSync(dir).filter(f => /\.html?$/i.test(f)) : [];
  const lignes = new Map(); // une offre présente dans deux pages ne doit partir qu'une fois
  for (const f of fichiers) {
    try {
      const chemin = new URL(encodeURIComponent(f), dir);
      const r = lire(fs.readFileSync(chemin, 'utf8'), urls);
      const jour = fs.statSync(chemin).mtime.toLocaleDateString('sv');
      for (const o of r.offres) lignes.set(o.id + jour, { ...o, jour });
      console.log('OK ', f, r.carte, r.ed1 ? '1re' : '2e', r.offres.length, 'offres', r.alertes.map(a => '\n    ! ' + a).join(''));
    } catch (e) { console.log('NON', f, ':', e.message || e); process.exitCode = 1; }
  }
  console.log(fichiers.length, 'pages,', lignes.size, 'offres');
  if (sec || !lignes.size) return;
  const tout = [...lignes.values()];
  for (let i = 0; i < tout.length; i += 500) {
    const r = await fetch(env.SUPABASE_URL + '/rest/v1/offres', {
      method: 'POST',
      headers: { apikey: env.SUPABASE_SECRET_KEY, 'Content-Type': 'application/json', Prefer: 'resolution=merge-duplicates' },
      body: JSON.stringify(tout.slice(i, i + 500)),
    });
    if (!r.ok) throw new Error(`Supabase ${r.status} : ${await r.text()}`);
  }
  console.log('envoyé dans Supabase');
}

if (process.argv[1] === new URL(import.meta.url).pathname || process.argv[1]?.endsWith('import.mjs')) {
  const urls = JSON.parse(fs.readFileSync(ici('../urls.json')));
  await (process.argv.includes('--liste') ? liste(urls) : importer(urls, process.argv.includes('--sec')));
}
