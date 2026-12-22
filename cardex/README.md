# Cardex : prix réels par état (FR, 1re / 2e édition), holos et rares Base, Jungle, Fossile, Rocket

1. Créer un projet Supabase, coller `schema.sql` dans le SQL Editor.
2. `cardex/.env` : `SUPABASE_URL=https://xxx.supabase.co` et `SUPABASE_SECRET_KEY=sb_secret_...` (jamais commité).
3. `index.html` : remplir `SB_URL` et `SB_KEY` avec la clé **publishable** (jamais la secrète).
4. `node cardex/import.mjs --liste` puis ouvrir `cardex/liste.html` dans Chrome.
5. Sur chaque page : « voir plus » jusqu'à disparition, Ctrl+S « Page Web, complète » dans `cardex/pages/`.
6. `node cardex/import.mjs --sec` (vérifie), puis `node cardex/import.mjs` (envoie).

Il faut Node 22. `cardex/pages/` contient des pseudos de vendeurs : le dépôt est public, ne pas le commiter.
Republier des prix Cardmarket peut contrevenir à leurs conditions.
