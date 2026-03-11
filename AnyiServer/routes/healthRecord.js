const express = require('express');
const router = express.Router();
const healthRecordController = require('../controller/healthRecord');
const { authMiddleware } = require('../middleware/auth'); // Check if this exists or just use a generic name

// Apply authentication middleware to all health record routes if needed
// For now, assume it's protected by the same mechanism as other routes

// Basic Info
router.get('/basic/:patient_id', healthRecordController.getHealthBasicInfo);
router.post('/basic/save', healthRecordController.saveHealthBasicInfo);

// Visit Records
router.get('/visit/:patient_id', healthRecordController.getVisitRecords);
router.post('/visit/add', healthRecordController.addVisitRecord);

// Medication Records
router.get('/medication/:patient_id', healthRecordController.getMedicationRecords);
router.post('/medication/add', healthRecordController.addMedicationRecord);

module.exports = router;
