// Seeds the Bloxie web build's localStorage from tool/screenshot_seeds.json
// so store screenshots show a staged board. Paste into the DevTools console
// of the running web build, then call:
//
//   await seedBloxie('crossClear', { selected_skin: 'neon' }, '/seeds.json');
//   location.reload();
//
// shared_preferences on web stores each key as 'flutter.<key>' with a
// JSON-encoded value; the saved game is a JSON string (see GameSnapshot).
async function seedBloxie(gameName, prefOverrides = {}, seedsUrl = null) {
  const seeds = seedsUrl
    ? await (await fetch(seedsUrl)).json()
    : window.BLOXIE_SEEDS;
  if (!seeds) throw new Error('Set window.BLOXIE_SEEDS or pass seedsUrl');

  const game = gameName ? seeds.games[gameName] : null;
  if (gameName && !game) throw new Error(`Unknown game seed: ${gameName}`);

  const today = new Date().toISOString().slice(0, 10);
  const prefs = {
    ...seeds.basePrefs,
    daily_last_claim: today,
    ...prefOverrides,
  };

  localStorage.clear();
  for (const [key, value] of Object.entries(prefs)) {
    localStorage.setItem(`flutter.${key}`, JSON.stringify(value));
  }
  if (game) {
    localStorage.setItem('flutter.saved_game', JSON.stringify(encodeGame(game)));
  }
  return Object.keys(localStorage).sort();
}

function encodeGame(game) {
  const board = game.rows.flatMap((row) =>
    [...row].map((ch) => (ch === '.' ? 0 : Number(ch))),
  );
  if (board.length !== 64) throw new Error('Board must be 8x8');
  return JSON.stringify({
    v: 1,
    board,
    tray: game.tray,
    score: game.score,
    combo: game.combo,
    lines: game.lines,
    moves: game.moves,
    revive: false,
  });
}
