import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import { PORT } from './config.js';
import authRoutes from './routes/auth.js';
import brandRoutes from './routes/brands.js';
import modelRoutes from './routes/models.js';
import variantRoutes from './routes/variants.js';
import masterPartRoutes from './routes/master_parts.js';
import serviceRoutes from './routes/services.js';
import smpRoutes from './routes/service_master_parts.js';
import problemRoutes from './routes/problems.js';
import pslRoutes from './routes/problem_service_links.js';
import skuRoutes from './routes/skus.js';
import fitmentGroupRoutes from './routes/fitment_groups.js';
import groupCriteriaRoutes from './routes/group_criteria.js';
import fitmentRoutes from './routes/fitment.js';
import diagnosticsRoutes from './routes/diagnostics.js';

const app = express();
app.use(helmet());
app.use(cors());
app.use(express.json());

app.get('/health', (_, res)=> res.json({ ok: true }));

app.use('/auth', authRoutes);
app.use('/brands', brandRoutes);
app.use('/models', modelRoutes);
app.use('/variants', variantRoutes);
app.use('/master-parts', masterPartRoutes);
app.use('/services', serviceRoutes);
app.use('/service-master-parts', smpRoutes);
app.use('/problems', problemRoutes);
app.use('/problem-service-links', pslRoutes);
app.use('/skus', skuRoutes);
app.use('/fitment-groups', fitmentGroupRoutes);
app.use('/group-criteria', groupCriteriaRoutes);
app.use('/fitment', fitmentRoutes);
app.use('/diagnostics', diagnosticsRoutes);

app.listen(PORT, ()=> {
  console.log(`API running on http://localhost:${PORT}`);
});
