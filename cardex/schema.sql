-- À coller dans Supabase > SQL Editor (relançable sans perte).
create table if not exists offres (
  id bigint not null,            -- numéro d'offre Cardmarket
  jour date not null,            -- date de la page enregistrée : on garde l'historique
  carte text not null,           -- id TCGdex (base3-5)
  ed1 boolean not null,
  etat text not null check (etat in ('MT','NM','EX','GD','LP','PL','PO')),
  prix numeric(10,2) not null check (prix > 0),
  qte int not null default 1,
  vendeur text not null,
  commentaire text,
  primary key (id, jour)
);
-- Aucune règle RLS : le site public ne lit pas la table (vendeurs), seulement la vue ci-dessous.
alter table offres enable row level security;

create or replace view prix as
with dernier as (select carte, ed1, max(jour) as jour from offres group by carte, ed1)
select carte, ed1, etat, jour, count(*)::int as n, min(prix) as mini,
  round(percentile_cont(0.5) within group (order by prix)::numeric, 2) as mediane,
  round(avg(prix), 2) as moyenne, max(prix) as maxi
from offres join dernier using (carte, ed1, jour)
group by carte, ed1, etat, jour;
grant select on prix to anon;
