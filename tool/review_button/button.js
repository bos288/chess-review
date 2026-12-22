// The "Save review" bookmark button (see tool/calibrate.dart). Runs only when
// clicked, on a chess.com review page the user has open. It reads the move
// labels from the evaluation graph on screen and downloads them as one small
// file. It makes no requests, opens no pages and reads no account data.
(() => {
  const stop = (why) => alert('Save review: ' + why);
  const game = /\/game\/(live|daily)\/(\d+)/.exec(location.pathname);
  if (!game) return stop('open a game review on chess.com first.');

  // One graph point (radius 4) per move, left to right.
  const points = [];
  for (const p of document.querySelectorAll('path.highcharts-point')) {
    const at = /^M ([-\d.e+]+) [-\d.e+]+ A 4/.exec(p.getAttribute('d') || '');
    const label = /analysis-([A-Za-z]+)-bg/.exec(p.getAttribute('class') || '');
    if (at && label) points.push([parseFloat(at[1]), label[1]]);
  }
  points.sort((a, b) => a[0] - b[0]);
  const labels = points.map((p) => p[1]);
  if (!labels.length) {
    return stop('no move labels here yet. Wait until the review has finished and its graph is showing.');
  }
  // Only a hint for the importer: after moving between games without a
  // reload, the page can still hold the previous game's data.
  const date = /20\d\d\.\d\d\.\d\d/.exec(document.documentElement.innerHTML);

  const file = {
    format: 'chess-review-button-1',
    kind: game[1],
    id: game[2],
    title: document.title,
    date: date && date[0],
    labels: labels,
  };
  const url = URL.createObjectURL(
    new Blob([JSON.stringify(file)], { type: 'application/json' }));
  const a = document.createElement('a');
  a.href = url;
  a.download = 'chess-review-' + game[1] + '-' + game[2] + '.json';
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 10000);

  const count = (l) => labels.filter((x) => x === l).length;
  alert('Review saved: ' + labels.length + ' moves (' +
    count('brilliant') + ' brilliant, ' + count('greatFind') + ' great, ' +
    count('blunder') + ' blunder).');
})();
