import type { Knex } from 'knex';
import * as dotenv from 'dotenv'; dotenv.config();
const config: { [key: string]: Knex.Config } = {
  development: {
    client: 'mysql2',
    connection: {
      host: process.env.MYSQL_HOST,
      port: Number(process.env.MYSQL_PORT || 3306),
      user: process.env.MYSQL_USER,
      password: process.env.MYSQL_PASSWORD,
      database: process.env.MYSQL_DATABASE,
    },
    pool: { min: 0, max: 10 },
    migrations: { tableName: 'knex_migrations' }
  }
};
export default config;
