import { Router } from 'express';
import { db } from '../db.js';
import { requireAuth } from '../middleware/auth.js';
const router = Router();

router.get('/', requireAuth, async (req, res) => {
  const rows = await db('models').orderBy('id','desc');
  res.json(rows);
});
router.get('/:id', requireAuth, async (req, res) => {
  const row = await db('models').where({ id: req.params.id }).first();
  if (!row) return res.status(404).json({ error: 'models not found' });
  res.json(row);
});
router.post('/', requireAuth, async (req, res) => {
  const { brand_id, name, year_start, year_end, fuel_stages, features } = req.body;
  const [id] = await db('models').insert({
    brand_id, name, year_start, year_end,
    fuel_stages: fuel_stages ? JSON.stringify(fuel_stages) : null,
    features: features ? JSON.stringify(features) : null
  });
  const row = await db('models').where({ id }).first();
  res.status(201).json(row);
});
router.put('/:id', requireAuth, async (req, res) => {
  const { brand_id, name, year_start, year_end, fuel_stages, features } = req.body;
  await db('models').where({ id: req.params.id }).update({
    brand_id, name, year_start, year_end,
    fuel_stages: fuel_stages ? JSON.stringify(fuel_stages) : null,
    features: features ? JSON.stringify(features) : null
  });
  const row = await db('models').where({ id: req.params.id }).first();
  res.json(row);
});
router.delete('/:id', requireAuth, async (req, res) => {
  await db('models').where({ id: req.params.id }).delete();
  res.status(204).send();
});
export default router;
