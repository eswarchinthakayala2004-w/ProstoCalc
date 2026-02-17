const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));

// Routes
const authRoutes = require('./routes/auth');
const treatmentRoutes = require('./routes/treatment');
const consultationRoutes = require('./routes/consultation');
const clinicRoutes = require('./routes/clinic');
const engagementRoutes = require('./routes/engagement');
const chatRoutes = require('./routes/chat');
const habitRiskRoutes = require('./routes/habit_risk');
const exerciseRoutes = require('./routes/exercise');
const healthTrackerRoutes = require('./routes/health_trackers');
const aiRoutes = require('./routes/ai');

// Map paths to match old PHP files for zero-configuration transition
app.use('/', authRoutes);
app.use('/', treatmentRoutes);
app.use('/', consultationRoutes);
app.use('/', clinicRoutes);
app.use('/', engagementRoutes);
app.use('/', chatRoutes);
app.use('/', habitRiskRoutes);
app.use('/', exerciseRoutes);
app.use('/', healthTrackerRoutes);
app.use('/ai', aiRoutes);

// Health check
app.get('/health', (req, res) => {
    res.json({ status: 'success', message: 'Server is running', engine: 'Node.js/Express' });
});

// Start server
app.listen(PORT, '0.0.0.0', () => {
    console.log(`ProstoCalc Node.js Backend running on http://0.0.0.0:${PORT}`);
});
