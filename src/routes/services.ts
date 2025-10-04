import { Router } from 'express';
import { db } from '../db.js';
import { requireAuth } from '../middleware/auth.js';
const router = Router();

router.get('/', requireAuth, async (req, res) => {
  const items = await db('services').orderBy('id','desc');
  res.json(items);
});

router.get('/:id', requireAuth, async (req, res) => {
  const item = await db('services').where({ id: req.params.id }).first();
  if (!item) return res.status(404).json({ error: 'services not found' });
  res.json(item);
});

router.post('/', requireAuth, async (req, res) => {
  const data = (({ name, description }) => ({ name, description }))(req.body);
  const [id] = await db('services').insert(data);
  const item = await db('services').where({ id }).first();
  res.status(201).json(item);
});

router.put('/:id', requireAuth, async (req, res) => {
  const data = (({ name, description }) => ({ name, description }))(req.body);
  await db('services').where({ id: req.params.id }).update(data);
  const item = await db('services').where({ id: req.params.id }).first();
  res.json(item);
});

router.delete('/:id', requireAuth, async (req, res) => {
  await db('services').where({ id: req.params.id }).delete();
  res.status(204).send();
});

export default router;
