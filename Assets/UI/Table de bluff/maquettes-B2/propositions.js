/* GRAND CASINO — Table de bluff, maquettes B2. Dessins des planches de propositions (maîtres de jeu, table, cartes, salon, signalétique).
   Tout est dessiné ici, sans image importée : ce sont des intentions, pas des rendus de Roblox Studio. */
(function () {
'use strict';
var G = GC, T = G.POLICE_T;
function svg(vb, inner, extra) { return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="' + vb + '" ' + (extra || '') + '>' + inner + '</svg>'; }
function txt(x, y, s, o) {
  o = o || {};
  return '<text x="' + x + '" y="' + y + '" text-anchor="' + (o.a || 'middle') + '" font-family="' + (o.f || "'Segoe UI',Helvetica,Arial,sans-serif") + '" font-size="' + (o.t || 12) + '" fill="' + (o.c || '#cfc6b4') + '"' + (o.g ? ' font-weight="700"' : '') + (o.e ? ' letter-spacing="' + o.e + '"' : '') + '>' + s + '</text>';
}

/* ---------- maîtres de jeu ---------- */
var B1 = '#6b1728', B2 = '#4a0f1c';
var MAITRES = {
  va: { peau: '#eec4a2', chev: '#5a3420', coiffure: 'chignon', gilet: B1, gilet2: B2, coupe: 'droit', noeud: '#15100c', montre: 1 },
  vb: { peau: '#eec4a2', chev: '#5a3420', coiffure: 'queue', gilet: B1, gilet2: '#3a0b16', coupe: 'chale', noeud: '#7a1c30', gants: 1, montre: 1 },
  vc: { peau: '#eec4a2', chev: '#4f2c1a', coiffure: 'chignon', gilet: B1, gilet2: B2, coupe: 'croise', noeud: '#15100c', accessoire: 'broche', boucles: 1, montre: 1 },
  gabriel: { peau: '#d9a882', chev: '#17120e', coiffure: 'plaque', gilet: B1, gilet2: B2, coupe: 'droit', noeud: '#15100c', moustache: 1, accessoire: 'pochette', montre: 1 },
  helene: { peau: '#f2d0b4', chev: '#d2aa5c', coiffure: 'carre', gilet: B1, gilet2: '#3a0b16', coupe: 'chale', noeud: '#15100c', accessoire: 'broche', boucles: 1, sourcils: '#9a7a3a' },
  auguste: { peau: '#e2b694', chev: '#bdb8b0', coiffure: 'court', gilet: B1, gilet2: B2, coupe: 'croise', noeud: '#15100c', lunettes: 1, accessoire: 'chaine', sourcils: '#8d8691', jarretieres: 1 }
};
function portrait(cle) {
  var s = G.defs({}) + '<rect width="300" height="330" fill="url(#gVelours)"/>';
  for (var i = -8; i <= 8; i++) {
    var a = i * 10.5 * Math.PI / 180;
    s += '<line x1="150" y1="350" x2="' + (150 + Math.sin(a) * 460).toFixed(1) + '" y2="' + (350 - Math.cos(a) * 460).toFixed(1) + '" stroke="#e2ba5c" stroke-width="' + (i % 2 ? 1.2 : 2.6) + '" opacity=".3"/>';
  }
  s += '<circle cx="150" cy="150" r="118" fill="url(#gLueur)" opacity=".5"/>' +
    '<g transform="translate(150 318) scale(1.3)">' + G.maitre(MAITRES[cle]) + '</g>' +
    '<rect x="0" y="312" width="300" height="18" fill="url(#gLaque)"/><rect x="0" y="312" width="300" height="3" fill="#b89452"/>' +
    '<rect x="1.5" y="1.5" width="297" height="327" fill="none" stroke="url(#gLaiton)" stroke-width="3"/>';
  return svg('0 0 300 330', s);
}

/* ---------- table : formes vues de dessus ---------- */
function siege(x, y) { return '<rect x="' + (x - 13) + '" y="' + (y - 13) + '" width="26" height="26" rx="7" fill="url(#gVelours)" stroke="#b89452" stroke-width="2"/>'; }
function maitreDessus(x, y) { return '<circle cx="' + x + '" cy="' + y + '" r="14" fill="#6b1728" stroke="#e2ba5c" stroke-width="2"/>' + txt(x, y + 4, 'V', { c: '#faeed0', g: 1, t: 12 }); }
function camera(x, y, haut) {
  return '<path d="M' + (x - 60) + ',' + (y + (haut ? -34 : 34)) + ' L' + x + ',' + y + ' L' + (x + 60) + ',' + (y + (haut ? -34 : 34)) + '" fill="none" stroke="#8d8691" stroke-width="1.5" stroke-dasharray="5 4"/>' +
    '<rect x="' + (x - 11) + '" y="' + (y - 7) + '" width="22" height="14" rx="3" fill="#24212a" stroke="#8d8691" stroke-width="1.5"/>';
}
function planTable(forme) {
  var s = G.defs({}) + '<rect width="360" height="310" fill="#0f0d12"/>', cx = 180, cy = 150, i, a;
  if (forme === 'lune') {
    s += '<path d="M72,112 L288,112 A108,108 0 0 1 72,112 Z" fill="url(#gLaque)" stroke="url(#gLaiton)" stroke-width="3"/>' +
      '<path d="M90,122 L270,122 A90,90 0 0 1 90,122 Z" fill="url(#gFeutre)" stroke="#b89452" stroke-width="1.5"/>' + maitreDessus(180, 92);
    [-63, -22, 22, 63].forEach(function (d) { a = d * Math.PI / 180; s += siege(180 + Math.sin(a) * 128, 112 + Math.cos(a) * 128); });
    s += camera(180, 268) + txt(180, 302, 'vue de table, derrière les joueurs', { t: 10, c: '#8d8691' }) + txt(180, 26, '≈ 16 studs de large, 9 de profondeur', { t: 11 });
  } else {
    if (forme === 'octo') {
      var p = '', q = '';
      for (i = 0; i < 8; i++) { a = (i * 45 + 22.5) * Math.PI / 180; p += (i ? 'L' : 'M') + (cx + Math.cos(a) * 84).toFixed(1) + ',' + (cy + Math.sin(a) * 84).toFixed(1); q += (i ? 'L' : 'M') + (cx + Math.cos(a) * 70).toFixed(1) + ',' + (cy + Math.sin(a) * 70).toFixed(1); }
      s += '<path d="' + p + 'Z" fill="url(#gLaque)" stroke="url(#gLaiton)" stroke-width="3"/><path d="' + q + 'Z" fill="url(#gFeutre)" stroke="#b89452" stroke-width="1.5"/>';
    } else {
      s += '<circle cx="' + cx + '" cy="' + cy + '" r="80" fill="url(#gLaque)" stroke="url(#gLaiton)" stroke-width="3"/><circle cx="' + cx + '" cy="' + cy + '" r="67" fill="url(#gFeutre)" stroke="#b89452" stroke-width="1.5"/>';
    }
    s += '<path d="M180,128 L204,150 L180,172 L156,150 Z" fill="none" stroke="#e2ba5c" stroke-width="1.2" opacity=".6"/>' + maitreDessus(180, 46);
    [72, 144, 216, 288].forEach(function (d) { a = d * Math.PI / 180; s += siege(cx + Math.sin(a) * 106, cy - Math.cos(a) * 106); });
    s += camera(180, 268) + txt(180, 302, 'vue de table, côté ouvert', { t: 10, c: '#8d8691' }) + txt(180, 20, '⌀ ≈ 12 studs', { t: 11 });
  }
  return svg('0 0 360 310', s);
}
function tableFeutre(couleur, k) {
  var e = { feutre: couleur, k: k };
  var s = G.defs(e) + '<rect x="240" y="380" width="1120" height="470" fill="#0d0b10"/><ellipse cx="800" cy="652" rx="640" ry="230" fill="url(#gTapis)" opacity=".8"/>' + G.table(e) +
    '<ellipse cx="800" cy="592" rx="560" ry="230" fill="url(#gLueur)" opacity=".4"/>' + G.cartePlate(800, 598, { g: 1, lueur: 1 }) +
    G.cartePlate(492, 566, { face: 'R', rge: 1 }) + G.cartePlate(988, 690, {}) + G.cartePlate(1108, 566, { face: '8' });
  [-1.5, -.5, .5, 1.5].forEach(function (d) { s += G.cartePlate(398 + d * 17, 572 + Math.abs(d) * 1.5, { rot: d * 7 }); });
  return svg('240 380 1120 470', s);
}

/* ---------- salon : plan vu de dessus (x de -34 à 34, z de 55 à 98) ---------- */
function planSalon(etape) {
  var E = 11, X = function (x) { return 46 + (x + 34) * E; }, Z = function (z) { return 44 + (98 - z) * E; };
  var s = G.defs({}) + '<rect width="840" height="640" fill="#0c0b0f"/>';
  s += '<rect x="' + X(-34) + '" y="' + Z(98) + '" width="' + 68 * E + '" height="' + 43 * E + '" fill="#141217" stroke="none"/>';
  for (var gx = -30; gx <= 30; gx += 10) s += '<line x1="' + X(gx) + '" y1="' + Z(98) + '" x2="' + X(gx) + '" y2="' + Z(55) + '" stroke="#ffffff" stroke-opacity=".04"/>';
  for (var gz = 60; gz <= 95; gz += 10) s += '<line x1="' + X(-34) + '" y1="' + Z(gz) + '" x2="' + X(34) + '" y2="' + Z(gz) + '" stroke="#ffffff" stroke-opacity=".04"/>';
  /* murs nord, est, ouest ; côté sud ouvert sur l'atrium */
  s += '<path d="M' + X(-34) + ',' + Z(55) + ' L' + X(-34) + ',' + Z(98) + ' L' + X(34) + ',' + Z(98) + ' L' + X(34) + ',' + Z(55) + '" fill="none" stroke="url(#gLaiton)" stroke-width="5"/>' +
    '<rect x="' + (X(-9)) + '" y="' + (Z(98) - 4) + '" width="' + 18 * E + '" height="9" fill="#6b1728" stroke="#e2ba5c" stroke-width="1.5"/>' + txt(X(0), Z(98) - 12, 'mur nord : tableau « GRAND CASINO », rayons de laiton', { t: 11 });
  [-34, -12, 12, 34].forEach(function (x) { s += '<rect x="' + (X(x) - 9) + '" y="' + (Z(55) - 9) + '" width="18" height="18" fill="url(#gIvoire)" stroke="#b89452" stroke-width="1.5"/>'; });
  s += txt(X(0), Z(55) + 34, 'ENTRÉE — côté atrium, face à l’escalier nord', { t: 12, c: '#e2ba5c', e: 2, f: T, g: 1 });
  /* anciennes tables solo */
  [[-27, 92], [27, 92], [-27, 61], [27, 61]].forEach(function (p) {
    s += '<rect x="' + (X(p[0]) - 44) + '" y="' + (Z(p[1]) - 30) + '" width="88" height="60" rx="6" fill="none" stroke="#8d8691" stroke-width="1.2" stroke-dasharray="5 5" opacity=".55"/>';
  });
  s += txt(X(-27), Z(92) + 4, 'table solo rangée', { t: 9.5, c: '#8d8691' }) + txt(X(27), Z(92) + 4, 'table solo rangée', { t: 9.5, c: '#8d8691' });
  function poste(x, z, nom, sous, coul, actif, init) {
    var cx = X(x), cy = Z(z), r = '', a;
    r += '<circle cx="' + cx + '" cy="' + cy + '" r="' + 10.5 * E + '" fill="' + coul + '" opacity="' + (actif ? .22 : .08) + '" stroke="' + (actif ? '#b89452' : '#5a5060') + '" stroke-width="1.5" stroke-dasharray="' + (actif ? '0' : '6 5') + '"/>';
    r += '<path d="M' + (cx - Math.sin(1.05) * 13.5 * E).toFixed(1) + ',' + (cy + Math.cos(1.05) * 13.5 * E).toFixed(1) + ' A' + 13.5 * E + ',' + 13.5 * E + ' 0 0 0 ' + (cx + Math.sin(1.05) * 13.5 * E).toFixed(1) + ',' + (cy + Math.cos(1.05) * 13.5 * E).toFixed(1) + '" fill="none" stroke="#7fc79a" stroke-width="2" stroke-dasharray="3 5" opacity="' + (actif ? .8 : .3) + '"/>';
    if (actif) {
      r += '<circle cx="' + cx + '" cy="' + cy + '" r="' + 6 * E + '" fill="url(#gLaque)" stroke="url(#gLaiton)" stroke-width="3"/><circle cx="' + cx + '" cy="' + cy + '" r="' + 5 * E + '" fill="' + coul + '" stroke="#b89452"/>' + maitreDessus(cx, cy - 8 * E).replace('>V<', '>' + (init || 'V') + '<');
      [72, 144, 216, 288].forEach(function (d) { a = d * Math.PI / 180; r += siege(cx + Math.sin(a) * 8.2 * E, cy - Math.cos(a) * 8.2 * E); });
      r += '<rect x="' + (cx + 8.6 * E) + '" y="' + (cy + 8.2 * E) + '" width="14" height="14" fill="#0c0b0f" stroke="#e2ba5c" stroke-width="1.5"/>';
    } else {
      r += '<circle cx="' + cx + '" cy="' + cy + '" r="' + 6 * E + '" fill="none" stroke="#5a5060" stroke-width="2" stroke-dasharray="6 5"/>';
    }
    r += txt(cx, cy + (actif ? 4 : -4), nom, { t: 12, c: actif ? '#faeed0' : '#a59d8e', g: 1, f: T, e: 1 }) + txt(cx, cy + (actif ? 19 : 12), sous, { t: 9.5, c: actif ? '#f2deb0' : '#8d8691' });
    return r;
  }
  s += poste(0, 79, 'TABLE 1', 'Victoria', '#6b1728', true);
  s += poste(-23, 79, 'TABLE 2', etape >= 2 ? 'deuxième maître de jeu' : 'avant publication', '#6b1728', etape >= 2, 'M');
  s += poste(23, 79, 'CONTRAT SECRET', 'place réservée · Édouard', '#23406e', false);
  /* banquettes d'attente, totem de salon, jalons */
  [[-23, 58.5], [23, 58.5]].forEach(function (p) { s += '<rect x="' + (X(p[0]) - 55) + '" y="' + (Z(p[1]) - 9) + '" width="110" height="18" rx="6" fill="url(#gVelours)" stroke="#b89452" stroke-width="1.5"/>'; });
  s += txt(X(-23), Z(58.5) - 16, 'banquette d’attente', { t: 10 }) + txt(X(23), Z(58.5) - 16, 'banquette d’attente', { t: 10 });
  [57, 61, 65, 69].forEach(function (z, n) { s += '<path d="M' + X(0) + ',' + (Z(z) - 7) + ' L' + (X(0) + 11) + ',' + Z(z) + ' L' + X(0) + ',' + (Z(z) + 7) + ' L' + (X(0) - 11) + ',' + Z(z) + ' Z" fill="#e2ba5c" opacity="' + (.5 + n * .15) + '"/>'; });
  s += '<rect x="' + (X(8) - 8) + '" y="' + (Z(56.5) - 8) + '" width="16" height="16" fill="#0c0b0f" stroke="#e2ba5c" stroke-width="2"/>' + txt(X(8) + 14, Z(56.5) + 4, 'totem du salon', { t: 10, a: 'start' });
  /* échelle et légende */
  s += '<line x1="' + X(-34) + '" y1="600" x2="' + (X(-34) + 10 * E) + '" y2="600" stroke="#cfc6b4" stroke-width="2"/>' + txt(X(-34) + 5 * E, 618, '10 studs', { t: 11 }) +
    '<path d="M300,596 a10,10 0 0 0 20,0" fill="none" stroke="#7fc79a" stroke-width="2" stroke-dasharray="3 5"/>' + txt(328, 602, 'arc des spectateurs', { t: 11, a: 'start' }) +
    '<rect x="470" y="592" width="12" height="12" fill="#0c0b0f" stroke="#e2ba5c" stroke-width="1.5"/>' + txt(490, 602, 'lutrin de table', { t: 11, a: 'start' }) +
    '<path d="M610,591 L619,598 L610,605 L601,598 Z" fill="#e2ba5c"/>' + txt(628, 602, 'jalons du guidage', { t: 11, a: 'start' });
  return svg('0 0 840 640', s);
}

/* ---------- vues en élévation réutilisant le décor de la maquette ---------- */
function vue(e, vb) { var d = document.createElementNS('http://www.w3.org/2000/svg', 'svg'); G.dessiner(d, e, 'pc'); if (vb) d.setAttribute('viewBox', vb); d.removeAttribute('preserveAspectRatio'); return d.outerHTML; }

/* ---------- signalétique : écran du totem et parcours ---------- */
var ETATS = [
  ['Libre', '◇', '0 / 4', 'Aucune partie en cours', ['Me guider', 'Comment jouer ?'], '#cfc6b4'],
  ['Recherche de joueurs', '◈', '2 / 4', 'Deux places libres', ['Me guider', 'Comment jouer ?', 'Observer'], '#ffbe68'],
  ['Dernière place', '◆', '3 / 4', 'Une place libre', ['Me guider', 'Observer'], '#e2ba5c'],
  ['Départ imminent', '▲', '4 / 4', 'La partie commence', ['Observer'], '#e2ba5c'],
  ['En cours', '▶', '4 / 4', 'Tour 2 sur 3', ['Observer', 'Me prévenir'], '#7fc79a'],
  ['Résultats et revanche', '★', '3 / 4', 'Une place va peut-être se libérer', ['Me prévenir', 'Observer'], '#f2deb0'],
  ['Verrouillé', '■', '—', 'Table fermée pour l’instant', [], '#8d8691']
];
function totem(i, nomJeu) {
  var e = ETATS[i], h = '<div class="totem"><div class="tt">Tables ouvertes</div><div class="tj">' + (nomJeu || 'Sur Parole') + '</div><div class="tl">Table 1 · 2e étage · Salon des cartes</div>' +
    '<div class="te" style="color:' + e[5] + '"><span>' + e[1] + '</span> ' + e[0] + '</div><div class="tn">' + e[2] + '</div><div class="tl">' + e[3] + '</div><div class="ta">';
  e[4].forEach(function (a) { h += '<span>' + a + '</span>'; });
  return h + (e[4].length ? '' : '<em>aucune action</em>') + '</div></div>';
}
function parcours() {
  var s = G.defs({}) + '<rect width="900" height="250" fill="#0f0d12"/>';
  var P = [[70, 'Hall', 'totem « Tables ouvertes »'], [270, 'Ascenseur ou escalier', 'au choix du joueur'], [480, '2e étage', 'palier, panneau discret'], [690, 'Salon des cartes', 'enseigne et lutrin'], [840, 'Table', 'fin du guidage']];
  s += '<line x1="70" y1="110" x2="840" y2="110" stroke="#b89452" stroke-width="2" stroke-dasharray="2 9"/>';
  for (var x = 110; x < 820; x += 42) s += '<path d="M' + x + ',103 L' + (x + 10) + ',110 L' + x + ',117 L' + (x - 10) + ',110 Z" fill="#e2ba5c" opacity=".85"/>';
  P.forEach(function (p, i) {
    s += '<circle cx="' + p[0] + '" cy="110" r="24" fill="#17141c" stroke="url(#gLaiton)" stroke-width="3"/>' + txt(p[0], 116, String(i + 1), { t: 18, c: '#e2ba5c', g: 1, f: T }) +
      txt(p[0], 162, p[1], { t: 13, c: '#faeed0', g: 1 }) + txt(p[0], 180, p[2], { t: 11 });
  });
  s += txt(450, 40, 'Guidage local : jalons dorés visibles par le seul joueur qui l’a demandé', { t: 13, c: '#f2deb0' }) +
    txt(450, 226, 'Fin à l’arrivée ou après 90 s · ni téléportation, ni déplacement automatique, ni réservation à distance', { t: 11.5, c: '#a59d8e' });
  return svg('0 0 900 250', s);
}

function poser(id, html) { var e = document.getElementById(id); if (e) e.innerHTML = html; }
window.PROP = { portrait: portrait, planTable: planTable, tableFeutre: tableFeutre, planSalon: planSalon, vue: vue, totem: totem, parcours: parcours, poser: poser, ETATS: ETATS };
})();
