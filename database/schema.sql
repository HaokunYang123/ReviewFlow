-- =============================================
-- REVIEWFLOW DATABASE SCHEMA (SECURITY FIXED)
-- Run this in your Supabase SQL Editor
-- =============================================

-- First, drop existing tables and policies if they exist
DROP TABLE IF EXISTS photo_posts CASCADE;
DROP TABLE IF EXISTS referrals CASCADE;
DROP TABLE IF EXISTS feedback CASCADE;
DROP TABLE IF EXISTS sms_logs CASCADE;
DROP TABLE IF EXISTS clients CASCADE;
DROP TABLE IF EXISTS businesses CASCADE;
DROP VIEW IF EXISTS public_businesses CASCADE;

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =============================================
-- BUSINESSES TABLE
-- =============================================
CREATE TABLE businesses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    email TEXT,
    google_review_url TEXT,
    sms_template TEXT DEFAULT 'Hi {firstName}! 👋

Thanks for choosing us! We''d love to hear how everything went.

Could you take 30 seconds to share your experience?

{reviewLink}

- {businessName}',
    
    -- Telnyx Configuration (SENSITIVE - never expose publicly)
    telnyx_api_key TEXT,
    telnyx_phone TEXT,
    telnyx_profile_id TEXT,
    
    -- Auto-reply settings
    auto_reply_enabled BOOLEAN DEFAULT true,
    auto_reply_delay INTEGER DEFAULT 5,
    auto_reply_tone TEXT DEFAULT 'casual',
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_businesses_user_id ON businesses(user_id);

-- =============================================
-- CLIENTS TABLE
-- =============================================
CREATE TABLE clients (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    business_id UUID REFERENCES businesses(id) ON DELETE CASCADE,
    first_name TEXT NOT NULL,
    last_name TEXT,
    phone TEXT NOT NULL,
    status TEXT DEFAULT 'pending',
    scheduled_at TIMESTAMPTZ,
    sent_at TIMESTAMPTZ,
    reviewed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_clients_business_id ON clients(business_id);
CREATE INDEX idx_clients_status ON clients(status);

-- =============================================
-- SMS LOGS TABLE
-- =============================================
CREATE TABLE sms_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    business_id UUID REFERENCES businesses(id) ON DELETE CASCADE,
    client_id UUID REFERENCES clients(id) ON DELETE SET NULL,
    to_phone TEXT NOT NULL,
    message TEXT NOT NULL,
    telnyx_message_id TEXT,
    status TEXT DEFAULT 'queued',
    delivery_status TEXT,
    sent_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_sms_logs_business_id ON sms_logs(business_id);

-- =============================================
-- FEEDBACK TABLE
-- =============================================
CREATE TABLE feedback (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    business_id UUID REFERENCES businesses(id) ON DELETE CASCADE,
    client_id UUID REFERENCES clients(id) ON DELETE SET NULL,
    customer_name TEXT,
    rating INTEGER,
    feedback_text TEXT,
    contacted BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_feedback_business_id ON feedback(business_id);

-- =============================================
-- REFERRALS TABLE
-- =============================================
CREATE TABLE referrals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    business_id UUID REFERENCES businesses(id) ON DELETE CASCADE,
    referrer_name TEXT,
    referred_name TEXT NOT NULL,
    referred_phone TEXT NOT NULL,
    status TEXT DEFAULT 'pending',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_referrals_business_id ON referrals(business_id);

-- =============================================
-- PHOTO POSTS TABLE
-- =============================================
CREATE TABLE photo_posts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    business_id UUID REFERENCES businesses(id) ON DELETE CASCADE,
    description TEXT,
    location TEXT,
    photo_urls TEXT[],
    caption TEXT,
    status TEXT DEFAULT 'pending',
    posted_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_photo_posts_business_id ON photo_posts(business_id);

-- =============================================
-- ROW LEVEL SECURITY (RLS)
-- =============================================

ALTER TABLE businesses ENABLE ROW LEVEL SECURITY;
ALTER TABLE clients ENABLE ROW LEVEL SECURITY;
ALTER TABLE sms_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE feedback ENABLE ROW LEVEL SECURITY;
ALTER TABLE referrals ENABLE ROW LEVEL SECURITY;
ALTER TABLE photo_posts ENABLE ROW LEVEL SECURITY;

-- BUSINESSES: Owner can do everything
CREATE POLICY "Users can view own businesses" ON businesses
    FOR SELECT USING (auth.uid() = user_id);
    
CREATE POLICY "Users can insert own businesses" ON businesses
    FOR INSERT WITH CHECK (auth.uid() = user_id);
    
CREATE POLICY "Users can update own businesses" ON businesses
    FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own businesses" ON businesses
    FOR DELETE USING (auth.uid() = user_id);

-- CLIENTS: Owner access + anonymous can update status to 'reviewed'
CREATE POLICY "Users can view clients of own businesses" ON clients
    FOR SELECT USING (
        business_id IN (SELECT id FROM businesses WHERE user_id = auth.uid())
    );
    
CREATE POLICY "Users can insert clients to own businesses" ON clients
    FOR INSERT WITH CHECK (
        business_id IN (SELECT id FROM businesses WHERE user_id = auth.uid())
    );
    
CREATE POLICY "Users can update clients of own businesses" ON clients
    FOR UPDATE USING (
        business_id IN (SELECT id FROM businesses WHERE user_id = auth.uid())
    );

-- Allow anonymous users to update client status to 'reviewed' only
CREATE POLICY "Anonymous can mark client as reviewed" ON clients
    FOR UPDATE USING (true)
    WITH CHECK (status = 'reviewed');

-- SMS LOGS: Owner only
CREATE POLICY "Users can view SMS logs of own businesses" ON sms_logs
    FOR SELECT USING (
        business_id IN (SELECT id FROM businesses WHERE user_id = auth.uid())
    );
    
CREATE POLICY "Users can insert SMS logs to own businesses" ON sms_logs
    FOR INSERT WITH CHECK (
        business_id IN (SELECT id FROM businesses WHERE user_id = auth.uid())
    );

-- FEEDBACK: Owner can view, anyone can insert
CREATE POLICY "Users can view feedback of own businesses" ON feedback
    FOR SELECT USING (
        business_id IN (SELECT id FROM businesses WHERE user_id = auth.uid())
    );

CREATE POLICY "Anyone can submit feedback" ON feedback
    FOR INSERT WITH CHECK (true);

-- REFERRALS: Owner can view, anyone can insert
CREATE POLICY "Users can view referrals of own businesses" ON referrals
    FOR SELECT USING (
        business_id IN (SELECT id FROM businesses WHERE user_id = auth.uid())
    );

CREATE POLICY "Anyone can submit referrals" ON referrals
    FOR INSERT WITH CHECK (true);

-- PHOTO POSTS: Owner only
CREATE POLICY "Users can manage photo posts of own businesses" ON photo_posts
    FOR ALL USING (
        business_id IN (SELECT id FROM businesses WHERE user_id = auth.uid())
    );

-- =============================================
-- SECURE PUBLIC VIEW (for review page)
-- Only exposes safe columns, hides API keys
-- =============================================
CREATE VIEW public_businesses AS
SELECT id, name, google_review_url
FROM businesses;

-- Grant anonymous access to the safe view only
GRANT SELECT ON public_businesses TO anon;
GRANT SELECT ON public_businesses TO authenticated;

-- =============================================
-- FUNCTION: Update timestamp
-- =============================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_businesses_updated_at
    BEFORE UPDATE ON businesses
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- =============================================
-- SETUP COMPLETE
-- =============================================
