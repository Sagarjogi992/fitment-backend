import { Router } from 'express';
import { db } from '../db.js';
import { requireAuth } from '../middleware/auth.js';
const router = Router();
router.get('/', requireAuth, async (req,res)=>{
  const rows = await db('problem_service_links');
  res.json(rows);
});
router.post('/', requireAuth, async (req,res)=>{
  const { problem_id, service_id, probability, notes } = req.body;
  await db('problem_service_links').insert({ problem_id, service_id, probability, notes });
  res.status(201).json({ problem_id, service_id, probability, notes });
});
router.put('/', requireAuth, async (req,res)=>{
  const { problem_id, service_id, probability, notes } = req.body;
  await db('problem_service_links').where({ problem_id, service_id }).update({ probability, notes });
  res.json({ problem_id, service_id, probability, notes });
});
router.delete('/', requireAuth, async (req,res)=>{
  const { problem_id, service_id } = req.body;
  await db('problem_service_links').where({ problem_id, service_id }).delete();
  res.status(204).send();
});
export default router;
