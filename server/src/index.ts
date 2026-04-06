import express from 'express';
import cors from 'cors';
import path from 'path';
import dotenv from 'dotenv';
dotenv.config({ path: path.join(__dirname, '../../.env') });

import { initDb } from './db/setup';
import { migrate } from './db/migrate';
import publicRoutes from './routes/public';
import adminRoutes from './routes/admin';
import authRoutes from './routes/auth';

initDb();
migrate();

const app = express();
const PORT = process.env.PORT || 3001;

app.use(cors({ origin: ['http://localhost:5173','https://fixsa.store','https://www.fixsa.store'], credentials: true }));
app.use(express.json({ limit: '20mb' }));
app.use('/uploads', express.static(path.join(__dirname, '../uploads')));

app.use('/api', publicRoutes);
app.use('/api/admin', adminRoutes);
app.use('/api/auth', authRoutes);

app.get('/health', (_, res) => res.json({ status: 'ok' }));
app.listen(PORT, () => console.log(`🚀 http://localhost:${PORT}`));
