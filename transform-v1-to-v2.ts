// transform-v1-to-v2.ts - Fixed Deno script for v1 to v2 conversion
// deno run --allow-read transform-v1-to-v2.ts KnowYourTeam-SampleData.json
const v1Path = Deno.args[0] || 'KnowYourTeam-SampleData.json';
const v1Data = await Deno.readTextFile(v1Path);
const v1 = JSON.parse(v1Data);

const baseId = '550e8400-e29b-41d4-a716-446655440';

// People: retain full profileImageBase64, add v2 fields
const people = v1.people.map((p, i) => ({
  id: p.id,
  firstName: p.firstName,
  lastName: p.lastName,
  currentTitle: p.currentTitle,
  onboardDate: p.onboardDate,
  onboardTitle: p.onboardTitle,
  profileImageBase64: p.profileImageBase64, // Full base64 retained
  email: `${p.firstName.toLowerCase()}.${p.lastName.toLowerCase()}@company.com`,
  phone: null,
  customFields: p.customFields || {}
}));

// Teams
const teams = v1.teams.map(t => ({
  id: t.id,
  name: t.name,
  teamDescription: t.teamDescription || '',
  colorName: t.colorName
}));

// teamMemberships from memberIds
const teamMemberships = [];
let mid = 201;
v1.teams.forEach((team, teamIndex) => {
  team.memberIds.forEach((personId, personIndex) => {
    const person = people.find(p => p.id === personId);
    teamMemberships.push({
      id: `${baseId}${mid.toString().padStart(3, '0')}`,
      personId,
      teamId: team.id,
      startDate: person ? person.onboardDate : new Date().toISOString(),
      endDate: null,
      isActive: true
    });
    mid++;
  });
});

// Checksum: SHA256 of sorted IDs
const allIds = [...people.map(p => p.id), ...teams.map(t => t.id), ...teamMemberships.map(m => m.id)].sort().join(',');
const encoder = new TextEncoder();
const data = encoder.encode(allIds);
const hash = await crypto.subtle.digest('SHA-256', data);
const checksum = Array.from(new Uint8Array(hash)).map(b => b.toString(16).padStart(2, '0')).join('');

const v2 = {
  exportDate: new Date().toISOString(),
  version: '2.0',
  people,
  teams,
  teamMemberships,
  settings: null,
  peopleCount: people.length,
  teamsCount: teams.length,
  checksum
};

console.log(JSON.stringify(v2, null, 2));