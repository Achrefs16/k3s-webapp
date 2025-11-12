import pkg from 'pg';
import { Pool } from "pg";


const pool = new Pool({
  host: process.env.DB_HOST || 'db-service',
  port: process.env.DB_PORT ? parseInt(process.env.DB_PORT) : 5432,
  user: process.env.DB_USER || "postgres",  
  password: process.env.DB_PASSWORD ,
  database: process.env.DB_NAME || 'appdb',
  // optional: set connection timeout
});

export default pool;