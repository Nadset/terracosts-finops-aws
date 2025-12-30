CREATE TABLE IF NOT EXISTS aws_prices (
    id SERIAL PRIMARY KEY,
    resource_type VARCHAR(50),
    instance_type VARCHAR(50) UNIQUE,
    unit_price_hourly DECIMAL(10, 6),
    currency VARCHAR(3) DEFAULT 'EUR'
);

-- On remplit avec tes ressources actuelles
INSERT INTO aws_prices (resource_type, instance_type, unit_price_hourly) 
VALUES 
('ec2', 't3.micro', 0.0104),
('ec2', 't2.micro', 0.0116),
('rds', 'db.t4g.micro', 0.0160)
ON CONFLICT (instance_type) DO NOTHING;
