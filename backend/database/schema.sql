DROP TABLE IF EXISTS foo;

CREATE TABLE IF NOT EXISTS foo (
    id SERIAL PRIMARY KEY,
    text TEXT NOT NULL
);

INSERT INTO foo (text) VALUES ('First register');
INSERT INTO foo (text) VALUES ('Second register');