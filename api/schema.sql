-- WanderMate production PostgreSQL schema
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS citext;

CREATE TABLE users (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 email CITEXT UNIQUE NOT NULL,
 password_hash TEXT,
 email_verified_at TIMESTAMPTZ,
 status TEXT NOT NULL DEFAULT 'active' CHECK(status IN ('active','suspended','deleted')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE profiles (
 user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
 display_name VARCHAR(80) NOT NULL,
 age SMALLINT CHECK(age IS NULL OR age BETWEEN 18 AND 100),
 home_city VARCHAR(120),
 home_country VARCHAR(120),
 bio VARCHAR(800),
 avatar_url TEXT,
 travel_style TEXT,
 languages TEXT[] NOT NULL DEFAULT '{}',
 interests TEXT[] NOT NULL DEFAULT '{}',
 budget_min INTEGER,
 budget_max INTEGER,
 verification_level TEXT NOT NULL DEFAULT 'email',
 visibility TEXT NOT NULL DEFAULT 'public',
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE trips (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 destination VARCHAR(160) NOT NULL,
 country VARCHAR(120) NOT NULL,
 state VARCHAR(120),
 start_date DATE NOT NULL,
 end_date DATE NOT NULL,
 budget_min INTEGER,
 budget_max INTEGER,
 travel_style TEXT,
 looking_for VARCHAR(300),
 group_size_min SMALLINT DEFAULT 1,
 group_size_max SMALLINT DEFAULT 3,
 visibility TEXT NOT NULL DEFAULT 'public',
 status TEXT NOT NULL DEFAULT 'planned',
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 CHECK(end_date >= start_date)
);
CREATE INDEX trips_destination_idx ON trips(lower(destination));
CREATE INDEX trips_dates_idx ON trips(start_date,end_date);

CREATE TABLE itinerary_days (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 trip_id UUID NOT NULL REFERENCES trips(id) ON DELETE CASCADE,
 day_number INTEGER NOT NULL,
 title VARCHAR(160),
 details TEXT,
 UNIQUE(trip_id,day_number)
);

CREATE TABLE connections (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 sender_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 receiver_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 status TEXT NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','accepted','declined','blocked')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 UNIQUE(sender_id,receiver_id),
 CHECK(sender_id <> receiver_id)
);

CREATE TABLE conversations (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 connection_id UUID UNIQUE NOT NULL REFERENCES connections(id) ON DELETE CASCADE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE messages (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 conversation_id UUID NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
 sender_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 body VARCHAR(2000) NOT NULL,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX messages_conversation_idx ON messages(conversation_id,created_at);

CREATE TABLE blocks (
 blocker_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 blocked_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 PRIMARY KEY(blocker_id,blocked_id),
 CHECK(blocker_id <> blocked_id)
);

CREATE TABLE reports (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 reporter_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 reported_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 reason VARCHAR(500) NOT NULL,
 status TEXT NOT NULL DEFAULT 'open',
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE notifications (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 type TEXT NOT NULL,
 payload JSONB NOT NULL DEFAULT '{}',
 read_at TIMESTAMPTZ,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX notifications_user_idx ON notifications(user_id,created_at DESC);

CREATE TABLE password_reset_tokens (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 token_hash TEXT UNIQUE NOT NULL,
 expires_at TIMESTAMPTZ NOT NULL,
 used_at TIMESTAMPTZ
);

CREATE TABLE email_verification_tokens (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 token_hash TEXT UNIQUE NOT NULL,
 expires_at TIMESTAMPTZ NOT NULL,
 used_at TIMESTAMPTZ
);
