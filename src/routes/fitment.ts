import { Router } from 'express';
import { db } from '../db.js';
import { requireAuth } from '../middleware/auth.js';
const router = Router();

// POST /fitment/search { brand, model, year, features:[], fuel_stages:[] }
router.post('/search', requireAuth, async (req, res) => {
  const { brand, model, year, features = [], fuel_stages = [] } = req.body;
  // find groups whose criteria all match the given vehicle profile
  // Strategy: fetch candidate groups by BRAND/MODEL/YEAR_RANGE first, then verify FEATURE/FUEL_STAGE inclusions.
  const gc = db('group_criteria');
  const groupsByBrand = brand ? gc.clone().where({ crit_type: 'BRAND', crit_value: brand }) : gc.clone();
  let groupIdsQuery = db('group_criteria').select('group_id');
  if (brand) groupIdsQuery.whereIn('group_id', groupsByBrand.select('group_id'));
  if (model) groupIdsQuery.whereIn('group_id', db('group_criteria').where({ crit_type: 'MODEL', crit_value: model }).select('group_id'));
  if (year) {
    const allRanges = await db('group_criteria').where({ crit_type: 'YEAR_RANGE' });
    const okIds = allRanges.filter(r => {
      const v = String(r.crit_value).trim();
      if (/^\d{4}-\d{4}$/.test(v)) {
        const [s,e] = v.split('-').map(Number);
        return year >= s && year <= e;
      } else if (/^\d{4}$/.test(v)) {
        return year === Number(v);
      }
      return false;
    }).map(r => r.group_id);
    groupIdsQuery.whereIn('group_id', okIds.length ? okIds : [-1]);
  }
  const candidateGroupIds = (await groupIdsQuery).map((r:any)=>r.group_id);
  if (!candidateGroupIds.length) return res.json([]);

  // Filter by features/fuel_stages (each requested must be present at least once)
  const rows = await db('group_criteria').whereIn('group_id', candidateGroupIds);
  const grouped: Record<number, any[]> = {};
  rows.forEach(r => { grouped[r.group_id] = grouped[r.group_id] || []; grouped[r.group_id].push(r); });

  const matches = Object.entries(grouped).filter(([gid, list]: any) => {
    const hasAllFeatures = (features as string[]).every(f => list.some((r:any)=> r.crit_type==='FEATURE' && r.crit_value===f));
    const hasAllFuel = (fuel_stages as string[]).every(f => list.some((r:any)=> r.crit_type==='FUEL_STAGE' && r.crit_value===f));
    return hasAllFeatures && hasAllFuel;
  }).map(([gid]) => Number(gid));

  if (!matches.length) return res.json([]);

  const result = await db('fitment_groups as fg')
    .join('skus as s','s.id','fg.sku_id')
    .select('fg.id as fitment_group_id','s.id as sku_id','s.sku_code','s.name as sku_name')
    .whereIn('fg.id', matches);
  res.json(result);
});

export default router;
