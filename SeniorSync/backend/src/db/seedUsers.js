const { User } = require('../models/User');

async function seedDemoUsers() {
  const seniorEmail = 'margaret@seniorsync.app';
  const caregiverEmail = 'david@seniorsync.app';
  const demoPassword = 'SeniorSync2026!';

  let senior = await User.findOne({ email: seniorEmail });
  if (!senior) {
    const passwordHash = await User.hashPassword(demoPassword);
    senior = await User.create({
      name: 'Margaret Chen',
      email: seniorEmail,
      passwordHash,
      role: 'senior',
      age: 74,
      phone: '+1-555-0101',
      bloodType: 'O+',
      medicalNotes:
        'Mild hypertension, Type 2 diabetes managed with diet & oral medication. Penicillin allergy.',
    });
  }

  let caregiver = await User.findOne({ email: caregiverEmail });
  if (!caregiver) {
    const passwordHash = await User.hashPassword(demoPassword);
    caregiver = await User.create({
      name: 'David Chen',
      email: caregiverEmail,
      passwordHash,
      role: 'caregiver',
      phone: '+1-555-0199',
      linkedSeniorId: senior._id.toString(),
    });
  } else if (!caregiver.linkedSeniorId) {
    caregiver.linkedSeniorId = senior._id.toString();
    await caregiver.save();
  }

  return { senior, caregiver };
}

module.exports = { seedDemoUsers };
