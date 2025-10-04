import { Router } from 'express';
import { db } from '../db.js';
import { requireAuth } from '../middleware/auth.js';
const router = Router();

router.get('/', requireAuth, async (req, res) => {
  const items = await db('skus').orderBy('id','desc');
  res.json(items);
});

router.get('/:id', requireAuth, async (req, res) => {
  const item = await db('skus').where({ id: req.params.id }).first();
  if (!item) return res.status(404).json({ error: 'skus not found' });
  res.json(item);
});

router.post('/', requireAuth, async (req, res) => {
  const data = (({ sku_code, name, master_part_id, mrp_cents, currency }) => ({ sku_code, name, master_part_id, mrp_cents, currency }))(req.body);
  const [id] = await db('skus').insert(data);
  const item = await db('skus').where({ id }).first();
  res.status(201).json(item);
});

router.put('/:id', requireAuth, async (req, res) => {
  const data = (({ sku_code, name, master_part_id, mrp_cents, currency }) => ({ sku_code, name, master_part_id, mrp_cents, currency }))(req.body);
  await db('skus').where({ id: req.params.id }).update(data);
  const item = await db('skus').where({ id: req.params.id }).first();
  res.json(item);
});

router.delete('/:id', requireAuth, async (req, res) => {
  await db('skus').where({ id: req.params.id }).delete();
  res.status(204).send();
});

export default router;
