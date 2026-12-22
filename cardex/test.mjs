// node cardex/test.mjs — page FABRIQUÉE : ne prouve pas que le vrai HTML Cardmarket a cette forme
import assert from 'node:assert/strict';
import { lire } from './import.mjs';
const urls = { 'base3-5': 'Fossil/Gengar-FO5' };
const url = q => `<!-- saved from url=(0099)https://www.cardmarket.com/fr/Pokemon/Products/Singles/Fossil/Gengar-FO5${q} -->`;
const row = (id, etat, prix) => `<div id="articleRow${id}" class="row article-row"><a href="/fr/Pokemon/Users/Bob">Bob</a>
<a class="article-condition condition-${etat}"><span>${etat}</span></a><div class="product-comments"><span>port 5,00 €</span></div>
<span class="color-primary fw-bold">${prix} €</span><span class="item-count small">2</span></div>`;

const r = lire(url('?language=2&isFirstEd=Y') + row(1, 'nm', '1.234,50') + row(2, 'po', '7,00'), urls);
assert.deepEqual(r.offres[0], { id: 1, carte: 'base3-5', ed1: true, etat: 'NM', vendeur: 'Bob', prix: 1234.5, qte: 2, commentaire: 'port 5,00 €' });
assert.equal(r.offres[1].prix, 7);
assert.deepEqual(r.alertes, []);
assert.throws(() => lire(url('?isFirstEd=Y') + row(1, 'nm', '1,00'), urls), /Français/);
assert.throws(() => lire(url('?language=2') + row(1, 'nm', '1,00'), urls), /édition/);
assert.throws(() => lire(url('?language=2&isFirstEd=N'), urls), /aucune offre/);
assert.throws(() => lire(url('?language=2&isFirstEd=N') + row(1, 'zz', '1,00'), urls), /illisible/);
assert.equal(lire(url('?language=2&isFirstEd=N&minCondition=4') + row(1, 'nm', '1,00'), urls).alertes.length, 1);
console.log('tests OK');
