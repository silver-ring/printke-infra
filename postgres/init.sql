-- PrintKe Database Initialization Script
-- PostgreSQL 16

-- Create extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Create schemas
CREATE SCHEMA IF NOT EXISTS printke;

-- Set default schema
SET search_path TO printke, public;

-- Users table
CREATE TABLE IF NOT EXISTS printke.users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20) UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    role VARCHAR(50) DEFAULT 'customer',
    is_active BOOLEAN DEFAULT TRUE,
    is_verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Shops table (for print shops)
CREATE TABLE IF NOT EXISTS printke.shops (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    owner_id UUID REFERENCES printke.users(id) ON DELETE CASCADE,
    email VARCHAR(255),
    phone VARCHAR(20),
    address TEXT,
    city VARCHAR(100),
    country VARCHAR(100) DEFAULT 'Kenya',
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    is_active BOOLEAN DEFAULT TRUE,
    rating DECIMAL(3, 2) DEFAULT 0.0,
    total_orders INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Documents table
CREATE TABLE IF NOT EXISTS printke.documents (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES printke.users(id) ON DELETE CASCADE,
    filename VARCHAR(255) NOT NULL,
    original_filename VARCHAR(255) NOT NULL,
    file_size INTEGER NOT NULL,
    file_type VARCHAR(50),
    s3_key VARCHAR(500) NOT NULL,
    s3_bucket VARCHAR(255) NOT NULL,
    page_count INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Orders table
CREATE TABLE IF NOT EXISTS printke.orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    order_number VARCHAR(50) UNIQUE NOT NULL,
    user_id UUID REFERENCES printke.users(id) ON DELETE CASCADE,
    shop_id UUID REFERENCES printke.shops(id) ON DELETE SET NULL,
    document_id UUID REFERENCES printke.documents(id) ON DELETE SET NULL,
    status VARCHAR(50) DEFAULT 'pending',
    total_amount DECIMAL(10, 2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'KES',
    copies INTEGER DEFAULT 1,
    color_mode VARCHAR(20) DEFAULT 'black_and_white',
    paper_size VARCHAR(20) DEFAULT 'A4',
    print_sides VARCHAR(20) DEFAULT 'single',
    delivery_method VARCHAR(50) DEFAULT 'pickup',
    delivery_address TEXT,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP WITH TIME ZONE
);

-- Payments table
CREATE TABLE IF NOT EXISTS printke.payments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    order_id UUID REFERENCES printke.orders(id) ON DELETE CASCADE,
    amount DECIMAL(10, 2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'KES',
    payment_method VARCHAR(50),
    payment_provider VARCHAR(50),
    transaction_id VARCHAR(255),
    status VARCHAR(50) DEFAULT 'pending',
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Reviews table
CREATE TABLE IF NOT EXISTS printke.reviews (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    order_id UUID REFERENCES printke.orders(id) ON DELETE CASCADE,
    user_id UUID REFERENCES printke.users(id) ON DELETE CASCADE,
    shop_id UUID REFERENCES printke.shops(id) ON DELETE CASCADE,
    rating INTEGER CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Notifications table
CREATE TABLE IF NOT EXISTS printke.notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES printke.users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50),
    is_read BOOLEAN DEFAULT FALSE,
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_users_email ON printke.users(email);
CREATE INDEX IF NOT EXISTS idx_users_phone ON printke.users(phone);
CREATE INDEX IF NOT EXISTS idx_shops_owner ON printke.shops(owner_id);
CREATE INDEX IF NOT EXISTS idx_shops_location ON printke.shops(latitude, longitude);
CREATE INDEX IF NOT EXISTS idx_documents_user ON printke.documents(user_id);
CREATE INDEX IF NOT EXISTS idx_orders_user ON printke.orders(user_id);
CREATE INDEX IF NOT EXISTS idx_orders_shop ON printke.orders(shop_id);
CREATE INDEX IF NOT EXISTS idx_orders_status ON printke.orders(status);
CREATE INDEX IF NOT EXISTS idx_payments_order ON printke.payments(order_id);
CREATE INDEX IF NOT EXISTS idx_reviews_shop ON printke.reviews(shop_id);
CREATE INDEX IF NOT EXISTS idx_notifications_user ON printke.notifications(user_id);

-- Create updated_at trigger function
CREATE OR REPLACE FUNCTION printke.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create triggers for updated_at
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON printke.users
    FOR EACH ROW EXECUTE FUNCTION printke.update_updated_at_column();

CREATE TRIGGER update_shops_updated_at BEFORE UPDATE ON printke.shops
    FOR EACH ROW EXECUTE FUNCTION printke.update_updated_at_column();

CREATE TRIGGER update_documents_updated_at BEFORE UPDATE ON printke.documents
    FOR EACH ROW EXECUTE FUNCTION printke.update_updated_at_column();

CREATE TRIGGER update_orders_updated_at BEFORE UPDATE ON printke.orders
    FOR EACH ROW EXECUTE FUNCTION printke.update_updated_at_column();

CREATE TRIGGER update_payments_updated_at BEFORE UPDATE ON printke.payments
    FOR EACH ROW EXECUTE FUNCTION printke.update_updated_at_column();

CREATE TRIGGER update_reviews_updated_at BEFORE UPDATE ON printke.reviews
    FOR EACH ROW EXECUTE FUNCTION printke.update_updated_at_column();

-- Grant permissions
GRANT ALL PRIVILEGES ON SCHEMA printke TO printke;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA printke TO printke;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA printke TO printke;

-- Insert sample data (optional)
-- INSERT INTO printke.users (email, password_hash, first_name, last_name, role)
-- VALUES ('admin@printke.com', crypt('admin123', gen_salt('bf')), 'Admin', 'User', 'admin');
