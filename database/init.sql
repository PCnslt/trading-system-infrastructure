-- Trading System Database Schema
-- Created: 2026-03-29

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    role ENUM('ADMIN', 'TRADER', 'VIEWER') DEFAULT 'TRADER',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Trading agents table
CREATE TABLE IF NOT EXISTS trading_agents (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    agent_type VARCHAR(50) NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    last_signal DECIMAL(5,2),
    last_confidence DECIMAL(3,2),
    last_recommendation VARCHAR(50),
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Agent signals history
CREATE TABLE IF NOT EXISTS agent_signals (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    agent_id BIGINT NOT NULL,
    symbol VARCHAR(10) NOT NULL,
    signal DECIMAL(5,2) NOT NULL,
    confidence DECIMAL(3,2) NOT NULL,
    recommendation VARCHAR(50) NOT NULL,
    reasoning TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (agent_id) REFERENCES trading_agents(id) ON DELETE CASCADE,
    INDEX idx_agent_symbol (agent_id, symbol),
    INDEX idx_created_at (created_at)
);

-- Portfolio table
CREATE TABLE IF NOT EXISTS portfolios (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    name VARCHAR(100) NOT NULL,
    initial_capital DECIMAL(15,2) DEFAULT 100000.00,
    current_value DECIMAL(15,2) DEFAULT 100000.00,
    cash_balance DECIMAL(15,2) DEFAULT 100000.00,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Positions table
CREATE TABLE IF NOT EXISTS positions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    portfolio_id BIGINT NOT NULL,
    symbol VARCHAR(10) NOT NULL,
    quantity DECIMAL(15,6) NOT NULL,
    avg_price DECIMAL(15,4) NOT NULL,
    current_price DECIMAL(15,4),
    position_type ENUM('LONG', 'SHORT') DEFAULT 'LONG',
    entry_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (portfolio_id) REFERENCES portfolios(id) ON DELETE CASCADE,
    INDEX idx_portfolio_symbol (portfolio_id, symbol)
);

-- Orders table
CREATE TABLE IF NOT EXISTS orders (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    portfolio_id BIGINT NOT NULL,
    symbol VARCHAR(10) NOT NULL,
    order_type ENUM('MARKET', 'LIMIT', 'STOP') DEFAULT 'MARKET',
    side ENUM('BUY', 'SELL') NOT NULL,
    quantity DECIMAL(15,6) NOT NULL,
    price DECIMAL(15,4),
    filled_price DECIMAL(15,4),
    status ENUM('PENDING', 'FILLED', 'CANCELLED', 'REJECTED') DEFAULT 'PENDING',
    agent_recommendation VARCHAR(100),
    reasoning TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    filled_at TIMESTAMP NULL,
    FOREIGN KEY (portfolio_id) REFERENCES portfolios(id) ON DELETE CASCADE,
    INDEX idx_portfolio_status (portfolio_id, status),
    INDEX idx_created_at (created_at)
);

-- Trade history
CREATE TABLE IF NOT EXISTS trades (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    portfolio_id BIGINT NOT NULL,
    symbol VARCHAR(10) NOT NULL,
    side ENUM('BUY', 'SELL') NOT NULL,
    quantity DECIMAL(15,6) NOT NULL,
    entry_price DECIMAL(15,4) NOT NULL,
    exit_price DECIMAL(15,4) NOT NULL,
    pnl DECIMAL(15,4),
    pnl_percentage DECIMAL(10,4),
    entry_date TIMESTAMP NOT NULL,
    exit_date TIMESTAMP NOT NULL,
    holding_days INT,
    agent_recommendation VARCHAR(100),
    FOREIGN KEY (portfolio_id) REFERENCES portfolios(id) ON DELETE CASCADE,
    INDEX idx_portfolio_symbol (portfolio_id, symbol),
    INDEX idx_exit_date (exit_date)
);

-- Chat messages
CREATE TABLE IF NOT EXISTS chat_messages (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT,
    agent_id BIGINT,
    message_type ENUM('USER', 'AGENT') NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    FOREIGN KEY (agent_id) REFERENCES trading_agents(id) ON DELETE SET NULL,
    INDEX idx_user_agent (user_id, agent_id),
    INDEX idx_created_at (created_at)
);

-- System configuration
CREATE TABLE IF NOT EXISTS system_config (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    config_key VARCHAR(100) UNIQUE NOT NULL,
    config_value TEXT,
    description TEXT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Insert default trading agents
INSERT IGNORE INTO trading_agents (name, agent_type, description) VALUES
('Technical Analyst', 'TECHNICAL', 'Analyzes price charts, trends, and technical indicators'),
('Fundamental Analyst', 'FUNDAMENTAL', 'Analyzes financial statements and valuation metrics'),
('Sentiment Analyst', 'SENTIMENT', 'Analyzes news, social media, and market sentiment'),
('Macro Economist', 'MACRO', 'Analyzes economic indicators and macroeconomic trends'),
('Crypto Specialist', 'CRYPTO', 'Focuses on cryptocurrencies and blockchain metrics'),
('Risk Manager', 'RISK', 'Manages position sizing and risk controls'),
('Options Strategist', 'OPTIONS', 'Specializes in options chains and trading strategies'),
('Quantitative Analyst', 'QUANT', 'Uses statistical models and machine learning'),
('Sector Specialist', 'SECTOR', 'Analyzes sector rotation and industry trends'),
('Compliance Expert', 'COMPLIANCE', 'Monitors regulatory compliance and legal requirements');

-- Insert default system configuration
INSERT IGNORE INTO system_config (config_key, config_value, description) VALUES
('MAX_POSITION_SIZE', '0.02', 'Maximum position size as percentage of portfolio (2%)'),
('STOP_LOSS_PERCENTAGE', '0.05', 'Default stop loss percentage (5%)'),
('TRADING_HOURS_START', '09:30:00', 'Market open time'),
('TRADING_HOURS_END', '16:00:00', 'Market close time'),
('CONSENSUS_THRESHOLD_BUY', '0.3', 'Signal threshold for BUY recommendation'),
('CONSENSUS_THRESHOLD_SELL', '-0.3', 'Signal threshold for SELL recommendation'),
('DEFAULT_PORTFOLIO_CAPITAL', '100000', 'Default starting capital for new portfolios');

-- Create default admin user (password: admin123)
INSERT IGNORE INTO users (username, email, password_hash, first_name, last_name, role) VALUES
('admin', 'admin@trading.com', '$2a$10$YourHashedPasswordHere', 'System', 'Administrator', 'ADMIN');

-- Create default portfolio for admin
INSERT IGNORE INTO portfolios (user_id, name) 
SELECT id, 'Default Portfolio' FROM users WHERE username = 'admin';