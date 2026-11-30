-- 0045: antwoorden van Claude komen pas bij andere gebruikers als Sem ze heeft nagekeken.
-- Tot nu toe stond een nieuw onderwerp uit een Claude-antwoord meteen aan (actief) voor iedereen. Via een
-- gemanipuleerde vraag kon zo onzin of een link in de gedeelde kennis komen. Nu: uit tot goedkeuring op
-- kadans.fit/coach-beheer.html (Nakijken → openen → Opslaan zet hem aan).

create or replace function public.coach_kennis_van_claude(
  onderwerp text, categorie text, antwoord text, soort text, trefwoorden text[], vragen text[], onbeantwoord_id bigint)
returns bigint language plpgsql security definer set search_path = public as $$
declare kid bigint; v text;
begin
  insert into public.coach_kennis (onderwerp, categorie, antwoord, soort, trefwoorden, bron, nakijken, actief)
  values (left(onderwerp, 120), left(coalesce(nullif(categorie, ''), 'algemeen'), 40), left(antwoord, 4000),
          case when soort in ('antwoord', 'buiten', 'arts') then soort else 'antwoord' end,
          coalesce(trefwoorden[1:12], '{}'), 'claude', true, false)
  returning id into kid;
  foreach v in array coalesce(vragen[1:6], '{}') loop
    if length(trim(v)) > 3 then
      insert into public.coach_vragen (kennis_id, vraag, herkomst) values (kid, left(trim(v), 300), 'gebruiker');
    end if;
  end loop;
  if onbeantwoord_id is not null then
    update public.coach_onbeantwoord set opgelost_kennis_id = kid where id = onbeantwoord_id;
  end if;
  return kid;
end $$;

-- Wat nog niet is nagekeken ook uitzetten (komt vanzelf terug zodra het is goedgekeurd).
update public.coach_kennis set actief = false where bron = 'claude' and nakijken and actief;
