-- My-travel-shop: 새 프로젝트 전용 초기 설정
BEGIN;
CREATE TABLE IF NOT EXISTS public.products (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 name TEXT NOT NULL UNIQUE,
 price INTEGER NOT NULL CHECK (price >= 0),
 description TEXT NOT NULL DEFAULT '',
 image_url TEXT DEFAULT '',
 is_active BOOLEAN NOT NULL DEFAULT TRUE
);
CREATE TABLE IF NOT EXISTS public.orders (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 customer_name TEXT NOT NULL CHECK (char_length(btrim(customer_name)) BETWEEN 1 AND 50),
 phone TEXT NOT NULL CHECK (phone ~ '^[0-9+() -]{8,20}$'),
 items JSONB NOT NULL CHECK (jsonb_typeof(items) = 'array' AND items <> '[]'::jsonb),
 total INTEGER NOT NULL CHECK (total >= 0),
 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
-- 공개 접근 권한과 정책 초기화
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.products, public.orders FROM PUBLIC, anon, authenticated;
GRANT SELECT ON public.products TO anon, authenticated;
GRANT INSERT (customer_name, phone, items, total) ON public.orders TO anon, authenticated;
DO $$
DECLARE p RECORD;
BEGIN
 FOR p IN SELECT schemaname, tablename, policyname FROM pg_policies
 WHERE schemaname = 'public' AND tablename IN ('products', 'orders')
 LOOP
 EXECUTE format('DROP POLICY %I ON %I.%I', p.policyname, p.schemaname, p.tablename);
 END LOOP;
END $$;
CREATE POLICY products_public_select ON public.products FOR SELECT TO anon, authenticated USING (TRUE);
CREATE POLICY orders_public_insert ON public.orders FOR INSERT TO anon, authenticated WITH CHECK (TRUE);
-- 예시 상품: 기존 상품은 덮어쓰지 않음
INSERT INTO public.products (name, price, description, image_url, is_active) VALUES
('일본 다카마쓰 온천 여행',399000,'3박 4일, 한적한 소도시와 온천을 즐기는 힐링 여행','',TRUE),
('제주 감성 힐링 여행',259000,'2박 3일, 푸른 바다와 감성 카페를 만나는 여행','',TRUE),
('베트남 다낭 휴양 여행',549000,'4박 5일, 리조트와 아름다운 해변을 즐기는 여행','',TRUE),
('오사카 미식 탐방',329000,'2박 3일, 일본의 다양한 먹거리와 도심 탐방','',TRUE),
('태국 방콕 자유 여행',459000,'3박 4일, 야시장과 사원, 현지 문화를 만나는 여행','',TRUE),
('스위스 알프스 감성 여행',1899000,'5박 7일, 알프스의 자연과 아름다운 풍경을 만나는 여행','',TRUE)
ON CONFLICT (name) DO NOTHING;
COMMIT;
