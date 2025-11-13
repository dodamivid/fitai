import express from 'express';
import cors from 'cors';
import { db } from './src/config/db.js';

const app = express();
app.use(cors());
app.use(express.json());

app.get('/ping', async (req, res) => {
  try {
    const [rows] = await db.query('SELECT 1+1 AS result');
    res.json({ ok: true, result: rows });
  } catch (err) {
    res.status(500).json({ ok: false, error: err.message });
  }
});

app.listen(3001, () => {
  console.log('Servidor corriendo en puerto 3001');
});
