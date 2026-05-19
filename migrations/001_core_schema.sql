-- Migration 001: Core schema
-- ArtisanConnect MVP — Nhost/Postgres
-- Date: 2026-05-19

-- Enable PostGIS for geospatial queries
CREATE EXTENSION IF NOT EXISTS postgis;

-- Enable pgcrypto for UUID generation (if not already available)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================================
-- 1. PROFILES (extension utilisateur liée à auth.users de Nhost)
-- ============================================================================

CREATE TABLE profiles (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL UNIQUE,  -- FK to auth.users (managed by Nhost)
    phone           VARCHAR(20),
    first_name      VARCHAR(100) NOT NULL,
    last_name       VARCHAR(100) NOT NULL,
    avatar_url      TEXT,
    role            VARCHAR(20) NOT NULL DEFAULT 'customer' CHECK (role IN ('customer', 'artisan')),
    preferred_language VARCHAR(5) NOT NULL DEFAULT 'fr',
    notification_enabled BOOLEAN NOT NULL DEFAULT true,
    fcm_token       TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_profiles_user_id ON profiles(user_id);
CREATE INDEX idx_profiles_role ON profiles(role);

-- ============================================================================
-- 2. CATEGORIES
-- ============================================================================

CREATE TABLE categories (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(100) NOT NULL,
    slug            VARCHAR(100) NOT NULL UNIQUE,
    icon            VARCHAR(50),
    description     TEXT,
    is_active       BOOLEAN NOT NULL DEFAULT true,
    sort_order      INTEGER NOT NULL DEFAULT 0
);

CREATE INDEX idx_categories_slug ON categories(slug);
CREATE INDEX idx_categories_active ON categories(is_active);

-- ============================================================================
-- 3. SKILLS
-- ============================================================================

CREATE TABLE skills (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    category_id     UUID NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
    name            VARCHAR(150) NOT NULL,
    description     TEXT
);

CREATE INDEX idx_skills_category ON skills(category_id);

-- ============================================================================
-- 4. ARTISAN PROFILES
-- ============================================================================

CREATE TABLE artisan_profiles (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID NOT NULL UNIQUE REFERENCES profiles(user_id) ON DELETE CASCADE,
    bio                 TEXT,
    years_experience    INTEGER,
    min_displacement_fee INTEGER,  -- FCFA
    payment_methods     JSONB DEFAULT '["cash"]',
    is_verified         BOOLEAN NOT NULL DEFAULT false,
    is_verified_plus    BOOLEAN NOT NULL DEFAULT false,
    verification_status VARCHAR(20) NOT NULL DEFAULT 'pending'
                        CHECK (verification_status IN ('pending', 'approved', 'rejected')),
    average_rating      FLOAT NOT NULL DEFAULT 0.0,
    total_reviews       INTEGER NOT NULL DEFAULT 0,
    total_completed_jobs INTEGER NOT NULL DEFAULT 0,
    search_vector       TSVECTOR,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_artisan_user ON artisan_profiles(user_id);
CREATE INDEX idx_artisan_verified ON artisan_profiles(is_verified);
CREATE INDEX idx_artisan_status ON artisan_profiles(verification_status);
CREATE INDEX idx_artisan_rating ON artisan_profiles(average_rating DESC);
CREATE INDEX idx_artisan_search ON artisan_profiles USING GIN(search_vector);

-- ============================================================================
-- 5. KYC DOCUMENTS
-- ============================================================================

CREATE TABLE kyc_documents (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    artisan_id          UUID NOT NULL REFERENCES artisan_profiles(id) ON DELETE CASCADE,
    id_photo_key        TEXT NOT NULL,
    professional_card_key TEXT NOT NULL,
    selfie_key          TEXT NOT NULL,
    diploma_photos_keys JSONB DEFAULT '[]',
    review_notes        TEXT,
    reviewed_by         UUID REFERENCES profiles(user_id),
    reviewed_at         TIMESTAMPTZ,
    status              VARCHAR(20) NOT NULL DEFAULT 'pending'
                        CHECK (status IN ('pending', 'approved', 'rejected')),
    rejection_reason    TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_kyc_artisan ON kyc_documents(artisan_id);
CREATE INDEX idx_kyc_status ON kyc_documents(status);

-- ============================================================================
-- 6. ZONES
-- ============================================================================

CREATE TABLE zones (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(100) NOT NULL,
    parent_zone_id  UUID REFERENCES zones(id),
    type            VARCHAR(20) NOT NULL CHECK (type IN ('commune', 'quartier')),
    coordinates     GEOGRAPHY(POINT, 4326),
    is_active       BOOLEAN NOT NULL DEFAULT true
);

CREATE INDEX idx_zones_type ON zones(type);
CREATE INDEX idx_zones_active ON zones(is_active);
CREATE INDEX idx_zones_coordinates ON zones USING GIST(coordinates);

-- ============================================================================
-- 7. UPLOADS (métadonnées fichiers)
-- ============================================================================

CREATE TABLE uploads (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES profiles(user_id) ON DELETE CASCADE,
    bucket          VARCHAR(100) NOT NULL,
    storage_key     TEXT NOT NULL UNIQUE,
    mime_type       VARCHAR(100),
    size_bytes      INTEGER,
    purpose         VARCHAR(50) NOT NULL CHECK (purpose IN (
        'avatar', 'kyc_id', 'kyc_card', 'kyc_selfie', 'kyc_diploma',
        'review_photo', 'request_photo'
    )),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_uploads_user ON uploads(user_id);
CREATE INDEX idx_uploads_purpose ON uploads(purpose);
CREATE INDEX idx_uploads_key ON uploads(storage_key);

-- ============================================================================
-- 8. JUNCTION TABLES (M2M)
-- ============================================================================

CREATE TABLE artisan_profile_categories (
    artisan_id  UUID NOT NULL REFERENCES artisan_profiles(id) ON DELETE CASCADE,
    category_id UUID NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
    PRIMARY KEY (artisan_id, category_id)
);

CREATE TABLE artisan_profile_skills (
    artisan_id UUID NOT NULL REFERENCES artisan_profiles(id) ON DELETE CASCADE,
    skill_id   UUID NOT NULL REFERENCES skills(id) ON DELETE CASCADE,
    PRIMARY KEY (artisan_id, skill_id)
);

CREATE TABLE artisan_profile_zones (
    artisan_id UUID NOT NULL REFERENCES artisan_profiles(id) ON DELETE CASCADE,
    zone_id    UUID NOT NULL REFERENCES zones(id) ON DELETE CASCADE,
    PRIMARY KEY (artisan_id, zone_id)
);

CREATE INDEX idx_apc_category ON artisan_profile_categories(category_id);
CREATE INDEX idx_aps_skill ON artisan_profile_skills(skill_id);
CREATE INDEX idx_apz_zone ON artisan_profile_zones(zone_id);

-- ============================================================================
-- 9. REQUESTS (demandes ouvertes)
-- ============================================================================

CREATE TABLE requests (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id         UUID NOT NULL REFERENCES profiles(user_id) ON DELETE CASCADE,
    category_id         UUID NOT NULL REFERENCES categories(id),
    description         TEXT NOT NULL,
    zone_id             UUID NOT NULL REFERENCES zones(id),
    address_details     TEXT,
    urgency             VARCHAR(20) NOT NULL DEFAULT 'medium'
                        CHECK (urgency IN ('low', 'medium', 'high', 'emergency')),
    status              VARCHAR(20) NOT NULL DEFAULT 'open'
                        CHECK (status IN ('open', 'in_progress', 'completed', 'cancelled', 'expired')),
    assigned_artisan_id UUID REFERENCES artisan_profiles(id),
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at          TIMESTAMPTZ NOT NULL
);

CREATE INDEX idx_requests_customer ON requests(customer_id);
CREATE INDEX idx_requests_zone ON requests(zone_id);
CREATE INDEX idx_requests_category ON requests(category_id);
CREATE INDEX idx_requests_status ON requests(status);
CREATE INDEX idx_requests_expires ON requests(expires_at);
CREATE INDEX idx_requests_artisan ON requests(assigned_artisan_id);

-- ============================================================================
-- 10. BOOKINGS
-- ============================================================================

CREATE TABLE bookings (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id         UUID NOT NULL REFERENCES profiles(user_id) ON DELETE CASCADE,
    artisan_id          UUID NOT NULL REFERENCES artisan_profiles(id) ON DELETE CASCADE,
    category_id         UUID NOT NULL REFERENCES categories(id),
    description         TEXT NOT NULL,
    zone_id             UUID NOT NULL REFERENCES zones(id),
    address_details     TEXT,
    scheduled_date      TIMESTAMPTZ NOT NULL,
    status              VARCHAR(20) NOT NULL DEFAULT 'pending'
                        CHECK (status IN ('pending', 'accepted', 'rejected', 'in_progress', 'completed', 'cancelled', 'no_show')),
    payment_method      VARCHAR(20) NOT NULL DEFAULT 'cash'
                        CHECK (payment_method IN ('cash', 'wave', 'orange_money')),
    payment_status      VARCHAR(20) NOT NULL DEFAULT 'unpaid'
                        CHECK (payment_status IN ('unpaid', 'paid', 'refunded')),
    final_amount        INTEGER,  -- FCFA
    cancellation_reason TEXT,
    cancelled_by        VARCHAR(20) CHECK (cancelled_by IN ('customer', 'artisan')),
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_bookings_customer ON bookings(customer_id);
CREATE INDEX idx_bookings_artisan ON bookings(artisan_id);
CREATE INDEX idx_bookings_status ON bookings(status);
CREATE INDEX idx_bookings_scheduled ON bookings(scheduled_date);
CREATE INDEX idx_bookings_created ON bookings(created_at DESC);

-- ============================================================================
-- 11. REVIEWS
-- ============================================================================

CREATE TABLE reviews (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    booking_id          UUID NOT NULL UNIQUE REFERENCES bookings(id) ON DELETE CASCADE,
    customer_id         UUID NOT NULL REFERENCES profiles(user_id),
    artisan_id          UUID NOT NULL REFERENCES artisan_profiles(id),
    rating              INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    tags                JSONB DEFAULT '[]',
    comment             TEXT CHECK (char_length(comment) <= 500),
    photo_urls          JSONB DEFAULT '[]',
    is_public           BOOLEAN NOT NULL DEFAULT true,
    artisan_response    TEXT CHECK (char_length(artisan_response) <= 300),
    artisan_response_at TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_reviews_booking ON reviews(booking_id);
CREATE INDEX idx_reviews_artisan ON reviews(artisan_id);
CREATE INDEX idx_reviews_customer ON reviews(customer_id);
CREATE INDEX idx_reviews_rating ON reviews(rating);
CREATE INDEX idx_reviews_created ON reviews(created_at DESC);

-- ============================================================================
-- 12. MESSAGES (stockage permanent Nhost)
-- ============================================================================

CREATE TABLE messages (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    connectycube_id     VARCHAR(100) UNIQUE,  -- ID ConnectyCube pour déduplication
    sender_id           UUID NOT NULL REFERENCES profiles(user_id) ON DELETE CASCADE,
    receiver_id         UUID NOT NULL REFERENCES profiles(user_id) ON DELETE CASCADE,
    booking_id          UUID REFERENCES bookings(id),
    request_id          UUID REFERENCES requests(id),
    content             TEXT CHECK (char_length(content) <= 2000),
    audio_storage_key   TEXT,
    audio_duration_sec  INTEGER,
    message_type        VARCHAR(10) NOT NULL DEFAULT 'text'
                        CHECK (message_type IN ('text', 'audio', 'system')),
    is_read             BOOLEAN NOT NULL DEFAULT false,
    read_at             TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_messages_sender ON messages(sender_id);
CREATE INDEX idx_messages_receiver ON messages(receiver_id);
CREATE INDEX idx_messages_booking ON messages(booking_id);
CREATE INDEX idx_messages_request ON messages(request_id);
CREATE INDEX idx_messages_created ON messages(created_at DESC);
CREATE INDEX idx_messages_conversation ON messages(sender_id, receiver_id, created_at DESC);

-- ============================================================================
-- 13. REPORTS (litiges)
-- ============================================================================

CREATE TABLE reports (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reporter_id         UUID NOT NULL REFERENCES profiles(user_id) ON DELETE CASCADE,
    reported_user_id    UUID NOT NULL REFERENCES profiles(user_id),
    booking_id          UUID NOT NULL REFERENCES bookings(id),
    reason              VARCHAR(50) NOT NULL
                        CHECK (reason IN ('no_show', 'poor_work', 'overcharging', 'harassment', 'other')),
    description         TEXT NOT NULL,
    evidence_photo_urls JSONB DEFAULT '[]',
    status              VARCHAR(20) NOT NULL DEFAULT 'open'
                        CHECK (status IN ('open', 'under_review', 'resolved', 'dismissed')),
    resolution_notes    TEXT,
    resolved_by         UUID REFERENCES profiles(user_id),
    resolved_at         TIMESTAMPTZ,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_reports_reporter ON reports(reporter_id);
CREATE INDEX idx_reports_reported ON reports(reported_user_id);
CREATE INDEX idx_reports_booking ON reports(booking_id);
CREATE INDEX idx_reports_status ON reports(status);

-- ============================================================================
-- 14. BLOCKS (blocages)
-- ============================================================================

CREATE TABLE blocks (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    blocker_id      UUID NOT NULL REFERENCES profiles(user_id) ON DELETE CASCADE,
    blocked_id      UUID NOT NULL REFERENCES profiles(user_id),
    reason          VARCHAR(50) NOT NULL
                    CHECK (reason IN ('comportement_inapproprié', 'harcèlement', 'arnaque', 'autre')),
    reason_details  TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(blocker_id, blocked_id)
);

CREATE INDEX idx_blocks_blocker ON blocks(blocker_id);
CREATE INDEX idx_blocks_blocked ON blocks(blocked_id);

-- ============================================================================
-- 15. APP SETTINGS
-- ============================================================================

CREATE TABLE app_settings (
    id      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    key     VARCHAR(100) NOT NULL UNIQUE,
    value   JSONB NOT NULL
);

-- ============================================================================
-- 16. CREDIT TRANSACTIONS (V2)
-- ============================================================================

CREATE TABLE credit_transactions (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    artisan_id      UUID NOT NULL REFERENCES artisan_profiles(id) ON DELETE CASCADE,
    type            VARCHAR(20) NOT NULL
                    CHECK (type IN ('purchase', 'consumption', 'refund', 'bonus')),
    amount          INTEGER NOT NULL,
    balance_after   INTEGER NOT NULL,
    reference_id    UUID,
    payment_reference VARCHAR(200),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_credit_artisan ON credit_transactions(artisan_id);
CREATE INDEX idx_credit_created ON credit_transactions(created_at DESC);

-- ============================================================================
-- 17. SUBSCRIPTIONS (V2)
-- ============================================================================

CREATE TABLE subscriptions (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    artisan_id      UUID NOT NULL REFERENCES artisan_profiles(id) ON DELETE CASCADE,
    plan            VARCHAR(20) NOT NULL CHECK (plan IN ('basic', 'premium')),
    start_date      DATE NOT NULL,
    end_date        DATE NOT NULL,
    status          VARCHAR(20) NOT NULL DEFAULT 'active'
                    CHECK (status IN ('active', 'expired', 'cancelled')),
    auto_renew      BOOLEAN NOT NULL DEFAULT false,
    payment_reference VARCHAR(200),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_subscriptions_artisan ON subscriptions(artisan_id);
CREATE INDEX idx_subscriptions_status ON subscriptions(status);

-- ============================================================================
-- TRIGGERS & FUNCTIONS
-- ============================================================================

-- Trigger: auto-update updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_updated_at_profiles
    BEFORE UPDATE ON profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER set_updated_at_artisan_profiles
    BEFORE UPDATE ON artisan_profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER set_updated_at_kyc_documents
    BEFORE UPDATE ON kyc_documents
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER set_updated_at_requests
    BEFORE UPDATE ON requests
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER set_updated_at_bookings
    BEFORE UPDATE ON bookings
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER set_updated_at_reviews
    BEFORE UPDATE ON reviews
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER set_updated_at_reports
    BEFORE UPDATE ON reports
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER set_updated_at_subscriptions
    BEFORE UPDATE ON subscriptions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Trigger: update average_rating on artisan_profiles after review insert/update
CREATE OR REPLACE FUNCTION update_artisan_rating()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE artisan_profiles
    SET
        average_rating = (
            SELECT COALESCE(AVG(r.rating), 0)
            FROM reviews r
            WHERE r.artisan_id = NEW.artisan_id
              AND r.created_at > NOW() - INTERVAL '12 months'
              AND r.is_public = true
        ),
        total_reviews = (
            SELECT COUNT(*)
            FROM reviews
            WHERE artisan_id = NEW.artisan_id
              AND is_public = true
        )
    WHERE id = NEW.artisan_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_artisan_rating_after_review
    AFTER INSERT OR UPDATE ON reviews
    FOR EACH ROW EXECUTE FUNCTION update_artisan_rating();

-- Trigger: increment total_completed_jobs when booking completes
CREATE OR REPLACE FUNCTION increment_completed_jobs()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'completed' AND OLD.status != 'completed' THEN
        UPDATE artisan_profiles
        SET total_completed_jobs = total_completed_jobs + 1
        WHERE id = NEW.artisan_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_increment_completed_jobs
    AFTER UPDATE ON bookings
    FOR EACH ROW EXECUTE FUNCTION increment_completed_jobs();

-- Trigger: auto-expire requests past expires_at
CREATE OR REPLACE FUNCTION expire_old_requests()
RETURNS VOID AS $$
BEGIN
    UPDATE requests
    SET status = 'expired', updated_at = NOW()
    WHERE status = 'open' AND expires_at < NOW();
END;
$$ LANGUAGE plpgsql;

-- Trigger: auto-cancel pending bookings after 24h
CREATE OR REPLACE FUNCTION cancel_stale_bookings()
RETURNS VOID AS $$
BEGIN
    UPDATE bookings
    SET
        status = 'cancelled',
        cancellation_reason = 'Auto-cancelled: no response within 24h',
        cancelled_by = 'system',
        updated_at = NOW()
    WHERE status = 'pending' AND created_at < NOW() - INTERVAL '24 hours';
END;
$$ LANGUAGE plpgsql;

-- Function: computed relevance score for artisan search
-- To be used as a Hasura computed field:
-- CREATE FUNCTION artisan_search_score(artisan_profiles) RETURNS FLOAT AS ...
CREATE OR REPLACE FUNCTION artisan_search_score(ap artisan_profiles)
RETURNS FLOAT AS $$
BEGIN
    RETURN (ap.average_rating * 0.5)
         + (CASE WHEN ap.is_verified THEN 0.3 ELSE 0 END)
         + (CASE WHEN ap.is_verified_plus THEN 0.2 ELSE 0 END);
END;
$$ LANGUAGE plpgsql STABLE;

-- Function: full-text search vector update
CREATE OR REPLACE FUNCTION update_artisan_search_vector()
RETURNS TRIGGER AS $$
BEGIN
    NEW.search_vector = to_tsvector('french',
        COALESCE(NEW.bio, '') || ' ' ||
        COALESCE((
            SELECT string_agg(s.name, ' ')
            FROM artisan_profile_skills aps
            JOIN skills s ON s.id = aps.skill_id
            WHERE aps.artisan_id = NEW.id
        ), '')
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_search_vector
    BEFORE INSERT OR UPDATE ON artisan_profiles
    FOR EACH ROW EXECUTE FUNCTION update_artisan_search_vector();
