-- =========================================================================
-- Lab 8 : Sauvegarde, Restauration et Optimisation MySQL
-- =========================================================================

-- 1. Création de la base de données de test et des tables
CREATE DATABASE IF NOT EXISTS shop_db;
USE shop_db;

CREATE TABLE customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    total DECIMAL(10, 2) NOT NULL,
    status ENUM('pending', 'shipped', 'delivered') DEFAULT 'pending',
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- Insertion des données de test
INSERT INTO customers (name, email) VALUES
('Alice Martin', 'alice@example.com'),
('Bob Smith', 'bob@example.com'),
('Charlie Brown', 'charlie@example.com');

INSERT INTO orders (customer_id, total, status) VALUES
(1, 150.50, 'delivered'),
(2, 200.00, 'shipped'),
(3, 75.25, 'pending');

-- =========================================================================
-- 2. Préparation et vérification de la restauration
-- =========================================================================
-- Option 1 : Supprimer la base (DANGEREUX)
-- DROP DATABASE IF EXISTS shop_db;

-- Option 2 : Renommer la base (Recommandé pour les tests)
-- RENAME DATABASE shop_db TO shop_db_old;

-- Vérification après restauration
USE shop_db;
SELECT COUNT(*) FROM customers;
SELECT * FROM orders LIMIT 5;

-- =========================================================================
-- 3. Optimisation avec EXPLAIN et les Index
-- =========================================================================
-- Analyse de la requête avant indexation
EXPLAIN SELECT * FROM orders WHERE customer_id = 1;

-- Vérification des index existants
SHOW INDEX FROM orders;

-- Création d'un index simple
CREATE INDEX idx_orders_customer_id ON orders(customer_id);

-- Vérification de l'impact après indexation
EXPLAIN SELECT * FROM orders WHERE customer_id = 1;

-- Création d'un index composite (multi-colonnes)
CREATE INDEX idx_orders_customer_status ON orders(customer_id, status);

-- Requête avec WHERE, GROUP BY et ORDER BY
SELECT customer_id, SUM(total) as total_spent
FROM orders
WHERE status = 'delivered'
GROUP BY customer_id
ORDER BY total_spent DESC;

-- Index couvrant (Covering Index) pour optimiser la requête ci-dessus
CREATE INDEX idx_orders_status_customer ON orders(status, customer_id, total);

-- =========================================================================
-- 4. Slow Query Log (Identifier les problèmes en production)
-- =========================================================================
-- Activer le log des requêtes lentes
SET GLOBAL slow_query_log = 'ON';

-- Définir le seuil de temps (en secondes)
SET GLOBAL long_query_time = 1;

-- Spécifier le fichier de log
SET GLOBAL slow_query_log_file = '/var/log/mysql/slow.log';

-- Index basé sur l'analyse du Slow Query Log
CREATE INDEX idx_orders_total_date ON orders(total, order_date);

-- =========================================================================
-- 5. Dénormalisation utile (Éviter un JOIN coûteux)
-- =========================================================================
-- Ajout d'une colonne dénormalisée
ALTER TABLE orders ADD COLUMN customer_name VARCHAR(100);

-- Mise à jour des valeurs
UPDATE orders o
JOIN customers c ON o.customer_id = c.id
SET o.customer_name = c.name;
