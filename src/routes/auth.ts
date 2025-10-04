import { Router } from 'express';
import { db } from '../db.js';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { JWT_SECRET } from '../config.js';
const router = Router();

router.post('/register', async (req, res) => {
  const { email, password, role } = req.body;
  if (!email || !password) return res.status(400).json({ error: 'email and password required' });
  const exists = await db('users').where({ email }).first();
  if (exists) return res.status(409).json({ error: 'email already registered' });
  const hash = await bcrypt.hash(password, 10);
  const [id] = await db('users').insert({ email, password_hash: hash, role: role || 'user' });
  res.json({ id, email, role: role || 'user' });
});

router.post('/login', async (req, res) => {
  const { email, password } = req.body;
  const user = await db('users').where({ email, is_active: 1 }).first();
  if (!user) return res.status(401).json({ error: 'invalid credentials' });
  const ok = await bcrypt.compare(password, user.password_hash);
  if (!ok) return res.status(401).json({ error: 'invalid credentials' });
  const token = jwt.sign({ id: user.id, role: user.role }, JWT_SECRET, { expiresIn: '12h' });
  res.json({ token, user: { id: user.id, email: user.email, role: user.role } });
});

export default router;
