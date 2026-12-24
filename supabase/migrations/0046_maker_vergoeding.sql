-- 0046_maker_vergoeding.sql
-- Telt betaalde maanden per code van een maker (influencer), voor de afspraak van 24-12-2026:
--   €1 per betaalde maand, en bij een vol jaar (12 betaalde maanden, of een jaarabonnement dat een jaar loopt) samen €20.
--
-- Gebruik (SQL Editor):
--   select public.create_maker_code('LOTTERUN', 'lotte.loopt');   -- 30 dagen Premium voor volgers, max 1000 keer
--   select * from public.maker_overzicht();                       -- stand per maker
-- De code voor de maker zelf (een jaar gratis) is een gewone create_promo(..., 'premium', 365, 1, ...).

alter table public.promo_codes add column if not exists maker text
  check (maker is null or char_length(maker) between 1 and 80);

create table if not exists public.subscription_payments (
  transaction_id text primary key,
  original_transaction_id text not null,
  user_id uuid references auth.users(id) on delete set null,
  code_hash text references public.promo_codes(code_hash) on delete set null,
  plan text not null check (plan in ('monthly', 'yearly')),
  paid_at timestamptz not null,
  refunded boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists subscription_payments_code_idx on public.subscription_payments (code_hash);
create index if not exists subscription_payments_user_idx on public.subscription_payments (user_id);

alter table public.subscription_payments enable row level security;
revoke all on public.subscription_payments from public, anon, authenticated;
grant select, insert, update on public.subscription_payments to service_role;

-- Bij elke betaling: de eerste makercode die deze gebruiker vóór de betaling inwisselde.
create or replace function public._payment_set_code()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  select r.code_hash into new.code_hash
  from public.promo_redemptions r
  join public.promo_codes c on c.code_hash = r.code_hash
  where r.user_id = new.user_id and c.maker is not null and r.redeemed_at <= new.paid_at
  order by r.redeemed_at
  limit 1;
  -- Account intussen verwijderd: de verlenging hoort bij dezelfde code als de eerdere betaling.
  if new.code_hash is null then
    select p.code_hash into new.code_hash
    from public.subscription_payments p
    where p.original_transaction_id = new.original_transaction_id and p.code_hash is not null
    limit 1;
  end if;
  return new;
end;
$$;
revoke execute on function public._payment_set_code() from public, anon, authenticated;

create or replace trigger payment_set_code before insert on public.subscription_payments
  for each row execute function public._payment_set_code();

create or replace function public.create_maker_code(code text, maker text, days int default 30, max_uses int default 1000)
returns text
language plpgsql
security definer set search_path = public, extensions
as $$
begin
  if coalesce(trim(create_maker_code.maker), '') = '' then
    raise exception 'Vul de naam van de maker in';
  end if;
  perform public.create_promo(create_maker_code.code, 'premium', create_maker_code.days,
    create_maker_code.max_uses, left('Maker: ' || trim(create_maker_code.maker), 80));
  update public.promo_codes p set maker = trim(create_maker_code.maker)
    where p.code_hash = public._promo_hash(create_maker_code.code);
  return 'Makercode aangemaakt voor ' || trim(create_maker_code.maker);
end;
$$;
revoke execute on function public.create_maker_code(text, text, int, int) from public, anon, authenticated;

-- Verdiend tot nu toe, per maker. maanden_na_jaar1 telt niet mee in het bedrag: de vergoeding geldt alleen het eerste jaar.
create or replace function public.maker_overzicht()
returns table (maker text, code_gebruikt bigint, betalende_volgers bigint, betaalde_maanden bigint,
               volle_jaren bigint, verdiend_euro bigint, maanden_na_jaar1 bigint)
language sql
stable
security definer set search_path = public
as $$
  with per_volger as (
    select c.maker,
           coalesce(p.user_id::text, p.original_transaction_id) as volger,
           count(*) filter (where p.plan = 'monthly') as maanden,
           bool_or(p.plan = 'yearly' and p.paid_at + interval '1 year' <= now()) as jaar_vol
    from public.subscription_payments p
    join public.promo_codes c on c.code_hash = p.code_hash
    where c.maker is not null and not p.refunded
    group by 1, 2
  ), geld as (
    select v.maker, count(*) as volgers, sum(v.maanden) as maanden,
           count(*) filter (where v.jaar_vol or v.maanden >= 12) as jaren,
           sum(case when v.jaar_vol or v.maanden >= 12 then 20 else v.maanden end) as euro,
           sum(greatest(v.maanden - 12, 0)) as extra
    from per_volger v group by 1
  ), codes as (
    select c.maker, sum(c.uses) as gebruikt from public.promo_codes c where c.maker is not null group by 1
  )
  select k.maker, k.gebruikt::bigint, coalesce(g.volgers, 0)::bigint, coalesce(g.maanden, 0)::bigint,
         coalesce(g.jaren, 0)::bigint, coalesce(g.euro, 0)::bigint, coalesce(g.extra, 0)::bigint
  from codes k left join geld g using (maker)
  order by 6 desc, 1;
$$;
revoke execute on function public.maker_overzicht() from public, anon, authenticated;
