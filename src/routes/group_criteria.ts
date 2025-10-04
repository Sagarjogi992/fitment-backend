import { Router } from 'express';
import { db } from '../db.js';
import { requireAuth } from '../middleware/auth.js';
const router = Router();

router.get('/', requireAuth, async (req, res) => {
  const items = await db('group_criteria').orderBy('id','desc');
  res.json(items);
});

router.get('/:id', requireAuth, async (req, res) => {
  const item = await db('group_criteria').where({ id: req.params.id }).first();
  if (!item) return res.status(404).json({ error: 'group_criteria not found' });
  res.json(item);
});

router.post('/', requireAuth, async (req, res) => {
  const data = (({ group_id, crit_type, crit_value }) => ({ group_id, crit_type, crit_value }))(req.body);
  const [id] = await db('group_criteria').insert(data);
  const item = await db('group_criteria').where({ id }).first();
  res.status(201).json(item);
});

router.put('/:id', requireAuth, async (req, res) => {
  const data = (({ group_id, crit_type, crit_value }) => ({ group_id, crit_type, crit_value }))(req.body);
  await db('group_criteria').where({ id: req.params.id }).update(data);
  const item = await db('group_criteria').where({ id: req.params.id }).first();
  res.json(item);
});

router.delete('/:id', requireAuth, async (req, res) => {
  await db('group_criteria').where({ id: req.params.id }).delete();
  res.status(204).send();
});

export default router;
