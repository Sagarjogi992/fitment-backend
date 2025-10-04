import { Router } from 'express';
import { db } from '../db.js';
import { requireAuth } from '../middleware/auth.js';
const router = Router();
router.get('/', requireAuth, async (req,res)=>{
  const rows = await db('service_master_parts');
  res.json(rows);
});
router.post('/', requireAuth, async (req,res)=>{
  const { service_id, master_part_id } = req.body;
  await db('service_master_parts').insert({ service_id, master_part_id });
  res.status(201).json({ service_id, master_part_id });
});
router.delete('/', requireAuth, async (req,res)=>{
  const { service_id, master_part_id } = req.body;
  await db('service_master_parts').where({ service_id, master_part_id }).delete();
  res.status(204).send();
});
export default router;
