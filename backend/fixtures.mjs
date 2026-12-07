export const projectId = 'demo-match-scoreboard';
export const matchId = 'community-cup';
export const official = { uid: 'fixture-official', email: 'referee@example.test', password: 'match-demo-only' };

export function demoMatch() {
  return {
    home: 'Northbridge',
    away: 'Harbour Town',
    state: { phase: 'firstHalf', homeScore: 1, awayScore: 0, revision: 0, updatedAt: Date.now() },
  };
}
