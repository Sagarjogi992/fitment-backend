import { Router } from 'express';
import { db } from '../db.js';
import { requireAuth } from '../middleware/auth.js';
const router = Router();

// POST /diagnostics/recommendations { problem_id }
router.post('/recommendations', requireAuth, async (req,res)=>{
  const { problem_id } = req.body;
  if (!problem_id) return res.status(400).json({ error: 'problem_id required' });
  const links = await db('problem_service_links as psl')
    .join('services as svc','svc.id','psl.service_id')
    .select('psl.service_id','svc.name as service','psl.probability','psl.notes')
    .where('psl.problem_id', problem_id)
    .orderBy('psl.probability','desc');

  const parts = await db('service_master_parts as smp')
    .join('master_parts as mp','mp.id','smp.master_part_id')
    .select('smp.service_id','mp.id as master_part_id','mp.name as master_part');

  const byService: any = {};
  for (const l of links) {
    byService[l.service_id] = byService[l.service_id] || { ...l, parts: [] };
  }
  for (const p of parts) {
    if (byService[p.service_id]) byService[p.service_id].parts.push({ id: p.master_part_id, name: p.master_part });
  }
  res.json(Object.values(byService));
});

export default router;
