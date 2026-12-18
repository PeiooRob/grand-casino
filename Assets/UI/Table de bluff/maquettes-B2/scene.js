/* GRAND CASINO — Table de bluff, maquettes B2. Décor commun dessiné en SVG, hors ligne.
   Repère de dessin : 1600 x 900. Vue de table fixe, depuis le côté ouvert (sud), identique pour tous les joueurs.
   Rien ici n'est un rendu de Roblox Studio : ce sont des dessins de proposition. */
(function () {
'use strict';

var VB = { pc: [0, 0, 1600, 900], man: [0, 0, 1600, 900], tab: [200, 0, 1200, 900], tel: [0, 96, 1600, 738] };

/* Sièges, dans le sens des aiguilles d'une montre vu de dessus : 0 devant à gauche (vous), 1 fond gauche, 2 fond droit, 3 devant à droite.
   x,y : bord de table ; ax,ay : ancrage de l'avatar ; px,py : plaque de nom ; cx,cy : cartes jouées ; mx,my : main posée. */
var SIEGES = [
  { x: 494, y: 754, ax: 446, ay: 794, px: 300, py: 812, cx: 612, cy: 690, mx: 566, my: 742, dos: 1 },
  { x: 305, y: 541, ax: 262, ay: 530, px: 262, py: 372, cx: 492, cy: 566, mx: 398, my: 572, dos: 0 },
  { x: 1295, y: 541, ax: 1338, ay: 530, px: 1338, py: 372, cx: 1108, cy: 566, mx: 1202, my: 572, dos: 0 },
  { x: 1106, y: 754, ax: 1154, ay: 794, px: 1300, py: 812, cx: 988, cy: 690, mx: 1034, my: 742, dos: 1 }
];
var CENTRE = { x: 800, y: 598 };
var VIC = { x: 800, y: 418, tx: 800, ty: 196 };

var JOUEURS = [
  { nom: 'Vous', haut: '#2f7f86', peau: '#e0b08a', chev: '#2a1a12' },
  { nom: 'Lina', haut: '#c98a2b', peau: '#f0c9a4', chev: '#5a2e1a' },
  { nom: 'Marco', haut: '#6f58a8', peau: '#b9835c', chev: '#15100c' },
  { nom: 'Sacha', haut: '#3f6fb0', peau: '#eec4a0', chev: '#c9a35a' }
];

var VICTORIA = { peau: '#eec4a2', chev: '#5a3420', coiffure: 'chignon', gilet: '#6b1728', gilet2: '#4a0f1c', coupe: 'droit', noeud: '#15100c', montre: 1 };

var FEUTRES = {
  bordeaux: ['#7d1d31', '#5a1424', '#34090f'],
  vert: ['#1f5a44', '#154232', '#0a241b'],
  anthracite: ['#3a3941', '#26252c', '#131217'],
  nuit: ['#23406e', '#152a4c', '#0a1528']
};

var POLICE_T = "'Josefin Sans','Gill Sans MT','Gill Sans','Century Gothic','Segoe UI',sans-serif";
var POLICE_C = "'Bodoni MT','Bodoni 72','Didot',Georgia,'Times New Roman',serif";

function defs(e) {
  var f = FEUTRES[(e && e.feutre) || 'bordeaux'];
  var k = (e && e.k) || '';
  return '<defs>' +
  '<linearGradient id="gMur" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#17141c"/><stop offset="1" stop-color="#0b0a0e"/></linearGradient>' +
  '<linearGradient id="gIvoire" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#b9ae98"/><stop offset=".45" stop-color="#f3ecdc"/><stop offset="1" stop-color="#a89d87"/></linearGradient>' +
  '<linearGradient id="gLaiton" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#f0d9a0"/><stop offset=".5" stop-color="#b89452"/><stop offset="1" stop-color="#77592a"/></linearGradient>' +
  '<linearGradient id="gLaitonH" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#77592a"/><stop offset=".5" stop-color="#f0d9a0"/><stop offset="1" stop-color="#77592a"/></linearGradient>' +
  '<linearGradient id="gVelours" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7a1c30"/><stop offset="1" stop-color="#360a14"/></linearGradient>' +
  '<linearGradient id="gLaque" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2a2630"/><stop offset=".5" stop-color="#121015"/><stop offset="1" stop-color="#060507"/></linearGradient>' +
  '<linearGradient id="gSol" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#0d0c10"/><stop offset="1" stop-color="#1a171e"/></linearGradient>' +
  '<radialGradient id="gTapis" cx=".5" cy=".45" r=".6"><stop offset="0" stop-color="#5a1424"/><stop offset="1" stop-color="#27060d"/></radialGradient>' +
  '<radialGradient id="gFeutre' + k + '" cx=".5" cy=".4" r=".62"><stop offset="0" stop-color="' + f[0] + '"/><stop offset=".65" stop-color="' + f[1] + '"/><stop offset="1" stop-color="' + f[2] + '"/></radialGradient>' +
  '<radialGradient id="gLueur"><stop offset="0" stop-color="#ffd58a" stop-opacity=".6"/><stop offset=".6" stop-color="#ffd58a" stop-opacity=".14"/><stop offset="1" stop-color="#ffd58a" stop-opacity="0"/></radialGradient>' +
  '<radialGradient id="gHalo"><stop offset="0" stop-color="#ffe2a0" stop-opacity=".85"/><stop offset=".7" stop-color="#e2ba5c" stop-opacity=".25"/><stop offset="1" stop-color="#e2ba5c" stop-opacity="0"/></radialGradient>' +
  '<radialGradient id="gVignette" cx=".5" cy=".56" r=".78"><stop offset=".5" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".72"/></radialGradient>' +
  '<pattern id="pDos" width="9" height="9" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="9" height="9" fill="#4a0f1c"/><rect width="4.5" height="9" fill="#6b1728"/></pattern>' +
  '<filter id="fVeines" x="0" y="0" width="100%" height="100%" color-interpolation-filters="sRGB"><feTurbulence type="fractalNoise" baseFrequency=".0035 .012" numOctaves="5" seed="23"/><feColorMatrix type="matrix" values="0 0 0 0 .9  0 0 0 0 .78  0 0 0 0 .55  1 0 0 0 0"/><feComponentTransfer><feFuncA type="table" tableValues="0 0 0 0 0 0 0 0 0 .7 0 0 0 0 0 0 0 0 0"/></feComponentTransfer><feComposite in2="SourceGraphic" operator="in"/></filter>' +
  '<filter id="fVeinesS" x="0" y="0" width="100%" height="100%" color-interpolation-filters="sRGB"><feTurbulence type="fractalNoise" baseFrequency=".02 .006" numOctaves="4" seed="5"/><feColorMatrix type="matrix" values="0 0 0 0 .42  0 0 0 0 .34  0 0 0 0 .26  1 0 0 0 0"/><feComponentTransfer><feFuncA type="table" tableValues="0 0 0 0 0 0 0 0 0 .8 0 0 0 0 0 0 0 0 0"/></feComponentTransfer><feComposite in2="SourceGraphic" operator="in"/></filter>' +
  '<filter id="fFlou" x="-20%" y="-40%" width="140%" height="180%"><feGaussianBlur stdDeviation="16"/></filter>' +
  '<clipPath id="cBaie"><rect x="566" y="40" width="468" height="372"/></clipPath>' +
  '</defs>';
}

function pilastre(x, w) {
  return '<rect x="' + x + '" y="30" width="' + w + '" height="384" fill="url(#gIvoire)"/>' +
    '<rect x="' + x + '" y="30" width="' + w + '" height="384" fill="#fff" filter="url(#fVeinesS)" opacity=".55"/>' +
    '<rect x="' + (x - 8) + '" y="30" width="' + (w + 16) + '" height="14" fill="url(#gLaiton)"/>' +
    '<rect x="' + (x - 4) + '" y="44" width="' + (w + 8) + '" height="8" fill="#b89452"/>' +
    '<rect x="' + (x - 1) + '" y="52" width="' + (w + 2) + '" height="5" fill="#8a6c38"/>' +
    '<rect x="' + (x - 6) + '" y="396" width="' + (w + 12) + '" height="18" fill="url(#gLaiton)"/>' +
    '<line x1="' + (x + w / 2) + '" y1="66" x2="' + (x + w / 2) + '" y2="388" stroke="#b89452" stroke-width="2" opacity=".55"/>';
}

function applique(cx, cy) {
  var s = '<circle cx="' + cx + '" cy="' + (cy - 24) + '" r="170" fill="url(#gLueur)" opacity=".75"/>';
  for (var i = -3; i <= 3; i++) {
    var a = i * 23 * Math.PI / 180, R = 66, c = Math.cos(a), n = Math.sin(a);
    var x2 = cx + n * R, y2 = cy - c * R;
    s += '<path d="M' + cx + ',' + cy + ' L' + (x2 - 10 * c).toFixed(1) + ',' + (y2 - 10 * n).toFixed(1) + ' L' + (x2 + 10 * c).toFixed(1) + ',' + (y2 + 10 * n).toFixed(1) + ' Z" fill="#ffe9b8" stroke="#b89452" stroke-width="1.5" opacity=".92"/>';
  }
  return s + '<rect x="' + (cx - 18) + '" y="' + (cy - 5) + '" width="36" height="13" rx="2" fill="url(#gLaiton)"/>';
}

function gradin(cx, cy, t) {
  var s = '';
  for (var i = 3; i >= 1; i--) {
    var r = t * i / 3;
    s += '<path d="M' + cx + ',' + (cy - r) + ' L' + (cx + r) + ',' + cy + ' L' + cx + ',' + (cy + r) + ' L' + (cx - r) + ',' + cy + ' Z" fill="' + (i % 2 ? '#b89452' : '#100d12') + '" stroke="#e2ba5c" stroke-width="1"/>';
  }
  return s;
}

function mur(e) {
  var s = '<rect x="0" y="0" width="1600" height="446" fill="url(#gMur)"/>' +
    '<rect x="0" y="0" width="1600" height="446" fill="#fff" filter="url(#fVeines)" opacity=".3"/>';
  [84, 1116].forEach(function (x) {
    s += '<rect x="' + x + '" y="66" width="400" height="328" fill="#0a090c" opacity=".55"/>' +
      '<rect x="' + x + '" y="66" width="400" height="328" fill="none" stroke="url(#gLaiton)" stroke-width="3.5"/>' +
      '<rect x="' + (x + 13) + '" y="79" width="374" height="302" fill="none" stroke="#b89452" stroke-width="1" opacity=".75"/>' +
      gradin(x + 13, 79, 13) + gradin(x + 387, 79, 13) + gradin(x + 13, 381, 13) + gradin(x + 387, 381, 13) +
      applique(x + 200, 226);
  });
  /* baie centrale : velours bordeaux et rayons de laiton */
  s += '<rect x="566" y="40" width="468" height="372" fill="url(#gVelours)"/><g clip-path="url(#cBaie)">';
  for (var i = -9; i <= 9; i++) {
    var a = i * 9.5 * Math.PI / 180;
    s += '<line x1="800" y1="430" x2="' + (800 + Math.sin(a) * 520).toFixed(1) + '" y2="' + (430 - Math.cos(a) * 520).toFixed(1) + '" stroke="#e2ba5c" stroke-width="' + (i % 2 ? 1.5 : 3.5) + '" opacity="' + (i % 2 ? .32 : .42) + '"/>';
  }
  s += '<circle cx="800" cy="430" r="150" fill="none" stroke="#e2ba5c" stroke-width="2" opacity=".4"/><circle cx="800" cy="430" r="250" fill="none" stroke="#e2ba5c" stroke-width="1.5" opacity=".3"/></g>' +
    '<rect x="566" y="40" width="468" height="372" fill="none" stroke="url(#gLaiton)" stroke-width="5"/>' +
    '<circle cx="800" cy="116" r="58" fill="#0f0d12" stroke="url(#gLaiton)" stroke-width="5"/><circle cx="800" cy="116" r="47" fill="none" stroke="#b89452" stroke-width="1.5"/>' +
    '<text x="802" y="133" text-anchor="middle" font-family="' + POLICE_T + '" font-weight="700" font-size="46" letter-spacing="3" fill="#e2ba5c">GC</text>';
  s += pilastre(516, 44) + pilastre(1040, 44) + pilastre(22, 40) + pilastre(1538, 40);
  /* corniche, lustre à gradins, plinthe */
  s += '<rect x="0" y="0" width="1600" height="26" fill="#08070a"/><rect x="0" y="26" width="1600" height="5" fill="url(#gLaitonH)"/><rect x="0" y="35" width="1600" height="2" fill="#b89452" opacity=".6"/>' +
    '<path d="M700,0 L900,0 L880,22 L720,22 Z" fill="url(#gLaiton)"/><path d="M730,22 L870,22 L852,40 L748,40 Z" fill="#ffe9b8"/><path d="M756,40 L844,40 L830,54 L770,54 Z" fill="url(#gLaiton)"/>' +
    '<rect x="0" y="412" width="1600" height="34" fill="#07060a"/><rect x="0" y="412" width="1600" height="3" fill="#b89452"/>';
  return s;
}

function sol() {
  var s = '<rect x="0" y="446" width="1600" height="454" fill="url(#gSol)"/>' +
    '<rect x="0" y="446" width="1600" height="454" fill="#fff" filter="url(#fVeines)" opacity=".16"/>';
  for (var i = -9; i <= 9; i++) {
    var xb = 800 + i * 200, xt = 800 + i * 200 * (446 - 240) / (900 - 240);
    s += '<line x1="' + xt.toFixed(1) + '" y1="446" x2="' + xb + '" y2="900" stroke="#b89452" stroke-width="1.5" opacity=".26"/>';
  }
  [468, 500, 546, 610, 700, 822].forEach(function (y) {
    s += '<line x1="0" y1="' + y + '" x2="1600" y2="' + y + '" stroke="#b89452" stroke-width="' + (1 + (y - 446) / 260).toFixed(2) + '" opacity=".2"/>';
  });
  s += '<ellipse cx="800" cy="652" rx="770" ry="266" fill="url(#gTapis)"/>' +
    '<ellipse cx="800" cy="652" rx="770" ry="266" fill="none" stroke="url(#gLaiton)" stroke-width="5"/>' +
    '<ellipse cx="800" cy="652" rx="744" ry="253" fill="none" stroke="#b89452" stroke-width="1.5" opacity=".7"/>';
  return s;
}

function table(e) {
  var k = (e && e.k) || '';
  var s = '<ellipse cx="800" cy="668" rx="545" ry="198" fill="#000" opacity=".6" filter="url(#fFlou)"/>' +
    '<ellipse cx="800" cy="630" rx="520" ry="190" fill="#050406"/>' +
    '<ellipse cx="800" cy="623" rx="520" ry="190" fill="none" stroke="#b89452" stroke-width="2.5" opacity=".85"/>' +
    '<ellipse cx="800" cy="600" rx="520" ry="190" fill="url(#gLaque)"/>' +
    '<ellipse cx="800" cy="600" rx="520" ry="190" fill="none" stroke="url(#gLaiton)" stroke-width="4"/>' +
    '<ellipse cx="800" cy="600" rx="474" ry="166" fill="url(#gFeutre' + k + ')" stroke="#b89452" stroke-width="3"/>' +
    '<ellipse cx="800" cy="600" rx="442" ry="152" fill="none" stroke="#e2ba5c" stroke-width="1.2" opacity=".45"/>' +
    '<path d="M800,540 L892,598 L800,656 L708,598 Z" fill="none" stroke="#e2ba5c" stroke-width="1.6" opacity=".5"/>' +
    '<path d="M800,554 L870,598 L800,642 L730,598 Z" fill="none" stroke="#e2ba5c" stroke-width="1" opacity=".4"/>';
  SIEGES.forEach(function (g) {
    s += '<rect x="' + (g.cx - 36) + '" y="' + (g.cy - 20) + '" width="72" height="40" rx="6" fill="none" stroke="#e2ba5c" stroke-width="1.2" opacity=".38"/>';
  });
  return s;
}

function cartePlate(x, y, o) {
  o = o || {};
  var w = o.g ? 92 : 60, h = o.g ? 50 : 33;
  var s = '<g transform="translate(' + x + ' ' + y + ') rotate(' + (o.rot || 0) + ')">';
  if (o.lueur) s += '<ellipse rx="' + (w * 1.15) + '" ry="' + (h * 1.25) + '" fill="url(#gHalo)"/>';
  s += '<rect x="' + (-w / 2 + 2) + '" y="' + (-h / 2 + 4) + '" width="' + w + '" height="' + h + '" rx="5" fill="#000" opacity=".5"/>';
  if (o.face) {
    s += '<rect x="' + (-w / 2) + '" y="' + (-h / 2) + '" width="' + w + '" height="' + h + '" rx="5" fill="#faf3e2" stroke="#b89452" stroke-width="1.5"/>' +
      '<text x="0" y="' + (h * .31) + '" text-anchor="middle" font-family="' + POLICE_C + '" font-size="' + (h * .86) + '" fill="' + (o.rge ? '#8d1524' : '#15100a') + '">' + o.face + '</text>';
  } else {
    s += '<rect x="' + (-w / 2) + '" y="' + (-h / 2) + '" width="' + w + '" height="' + h + '" rx="5" fill="url(#pDos)" stroke="#e2ba5c" stroke-width="1.5"/>' +
      '<path d="M0,' + (-h * .3) + ' L' + (h * .34) + ',0 L0,' + (h * .3) + ' L' + (-h * .34) + ',0 Z" fill="#2a070f" stroke="#e2ba5c" stroke-width="1"/>';
  }
  return s + '</g>';
}

function cheveuxJoueur(j) {
  return '<path d="M-32,-104 Q-35,-137 0,-139 Q35,-137 32,-104 L32,-116 Q16,-127 0,-125 Q-16,-127 -32,-116 Z" fill="' + j.chev + '"/>';
}

function avatarFace(g, j) {
  var s = '<g transform="translate(' + g.ax + ' ' + g.ay + ') scale(.94)"' + (j.absent ? ' opacity=".42"' : '') + '>' +
    '<rect x="-58" y="-130" width="116" height="156" rx="18" fill="url(#gVelours)" stroke="url(#gLaiton)" stroke-width="4"/>' +
    '<rect x="-45" y="-117" width="90" height="130" rx="10" fill="none" stroke="#b89452" stroke-width="1.2" opacity=".6"/>';
  if (!j.vide) {
    s += '<rect x="-40" y="-66" width="80" height="90" rx="10" fill="' + j.haut + '"/>' +
      '<rect x="-57" y="-62" width="21" height="66" rx="9" fill="' + j.haut + '"/><rect x="36" y="-62" width="21" height="66" rx="9" fill="' + j.haut + '"/>' +
      '<rect x="-10" y="-77" width="20" height="14" fill="' + j.peau + '"/>' +
      '<rect x="-30" y="-134" width="60" height="60" rx="15" fill="' + j.peau + '"/>' + cheveuxJoueur(j) +
      '<ellipse cx="-11" cy="-104" rx="3.6" ry="5" fill="#1a1208"/><ellipse cx="11" cy="-104" rx="3.6" ry="5" fill="#1a1208"/>' +
      '<path d="M-8,-89 Q0,-83 8,-89" fill="none" stroke="#1a1208" stroke-width="2.4" stroke-linecap="round"/>';
  }
  return s + '</g>';
}

function avatarDos(g, j) {
  var s = '<g transform="translate(' + g.ax + ' ' + g.ay + ') scale(1.2)"' + (j.absent ? ' opacity=".42"' : '') + '>';
  if (!j.vide) {
    s += '<rect x="-46" y="-18" width="92" height="100" rx="13" fill="' + j.haut + '"/>' +
      '<rect x="-10" y="-30" width="20" height="14" fill="' + j.peau + '"/>' +
      '<rect x="-31" y="-90" width="62" height="62" rx="15" fill="' + j.peau + '"/>' +
      '<path d="M-33,-54 L-33,-66 Q-34,-94 0,-96 Q34,-94 33,-66 L33,-54 Q33,-38 20,-36 L-20,-36 Q-33,-38 -33,-54 Z" fill="' + j.chev + '"/>';
  }
  s += '<rect x="-64" y="12" width="128" height="160" rx="19" fill="url(#gVelours)" stroke="url(#gLaiton)" stroke-width="4"/>' +
    '<rect x="-50" y="26" width="100" height="132" rx="11" fill="none" stroke="#b89452" stroke-width="1.3" opacity=".6"/>' +
    '<path d="M0,44 L16,62 L0,80 L-16,62 Z" fill="none" stroke="#e2ba5c" stroke-width="1.5" opacity=".7"/>';
  return s + '</g>';
}

/* Maître ou maîtresse de jeu. Origine : la taille, au bord de la table ; le personnage monte vers les y négatifs (215 de haut). */
function maitre(o) {
  o = o || VICTORIA;
  var peau = o.peau, ch = o.chev, gil = o.gilet || '#6b1728', gil2 = o.gilet2 || '#4a0f1c', main = o.gants ? '#f7f3ea' : peau;
  var bg = o.brasG || 0, bd = o.brasD || 0, s = '';
  /* cheveux derrière la tête */
  if (o.coiffure === 'chignon') s += '<circle cx="0" cy="-213" r="15" fill="' + ch + '"/><circle cx="0" cy="-213" r="15" fill="none" stroke="#00000033" stroke-width="2"/>';
  if (o.coiffure === 'queue') s += '<path d="M24,-196 Q58,-186 50,-128 Q46,-110 38,-112 Q44,-150 26,-176 Z" fill="' + ch + '"/>';
  if (o.coiffure === 'carre') s += '<rect x="-45" y="-196" width="90" height="70" rx="20" fill="' + ch + '"/>';
  /* bras */
  function bras(cote, ang) {
    var x = cote * 66, r = 'rotate(' + (-cote * ang) + ' ' + x + ' -108)';
    var t = '<g transform="' + r + '"><rect x="' + (x - 13) + '" y="-118" width="26" height="104" rx="12" fill="#f4f0e6" stroke="#cfc8b8" stroke-width="1"/>' +
      '<rect x="' + (x - 12) + '" y="-24" width="24" height="24" rx="9" fill="' + main + '"' + (o.gants ? ' stroke="#cfc8b8" stroke-width="1"' : '') + '/>';
    if (o.jarretieres) t += '<rect x="' + (x - 14) + '" y="-82" width="28" height="6" rx="2" fill="url(#gLaiton)"/>';
    if (o.montre && cote < 0) t += '<rect x="' + (x - 13) + '" y="-32" width="26" height="6" rx="2" fill="#b89452"/>';
    return t + '</g>';
  }
  s += bras(-1, bg) + bras(1, bd);
  /* chemise et gilet */
  s += '<path d="M-64,-110 Q-64,-121 -53,-121 L53,-121 Q64,-121 64,-110 L54,0 L-54,0 Z" fill="#f4f0e6"/>';
  if (o.coupe === 'croise') {
    s += '<path d="M-52,-121 L-18,-121 L16,-58 L26,-121 L52,-121 L49,0 L-49,0 Z" fill="' + gil + '"/>' +
      '<path d="M-18,-121 L16,-58 L8,-50 L-28,-116 Z" fill="' + gil2 + '"/>';
    [[-10, -40], [14, -40], [-10, -20], [14, -20]].forEach(function (p) { s += '<circle cx="' + p[0] + '" cy="' + p[1] + '" r="3.6" fill="#e2ba5c" stroke="#77592a" stroke-width=".8"/>'; });
  } else {
    s += '<path d="M-52,-121 L-17,-121 L0,-64 L17,-121 L52,-121 L49,0 L-49,0 Z" fill="' + gil + '"/>';
    if (o.coupe === 'chale') s += '<path d="M-17,-121 L0,-64 L-9,-58 Q-30,-88 -34,-121 Z" fill="' + gil2 + '"/><path d="M17,-121 L0,-64 L9,-58 Q30,-88 34,-121 Z" fill="' + gil2 + '"/>';
    else s += '<path d="M-17,-121 L0,-64 L17,-121" fill="none" stroke="' + gil2 + '" stroke-width="3"/>';
    [-48, -32, -16].forEach(function (y) { s += '<circle cx="0" cy="' + y + '" r="3.6" fill="#e2ba5c" stroke="#77592a" stroke-width=".8"/>'; });
  }
  s += '<path d="M-49,0 L49,0 L50,-10 L-50,-10 Z" fill="' + gil2 + '"/>';
  /* col, nœud papillon, insigne GC, plaque de nom */
  s += '<path d="M-17,-122 L-3,-112 L-12,-102 Z" fill="#fffdf6"/><path d="M17,-122 L3,-112 L12,-102 Z" fill="#fffdf6"/>' +
    '<path d="M-2,-112 L-17,-121 L-17,-102 Z M2,-112 L17,-121 L17,-102 Z" fill="' + (o.noeud || '#15100c') + '"/><rect x="-3.5" y="-116" width="7" height="9" rx="2" fill="' + (o.noeud || '#15100c') + '" stroke="#e2ba5c" stroke-width=".6"/>' +
    '<path d="M-31,-99 L-24,-91 L-31,-83 L-38,-91 Z" fill="#e2ba5c" stroke="#77592a" stroke-width=".8"/>' +
    '<rect x="20" y="-97" width="24" height="10" rx="1.5" fill="#e2ba5c" stroke="#77592a" stroke-width=".8"/><line x1="24" y1="-92" x2="40" y2="-92" stroke="#3a2c14" stroke-width="1.6"/>';
  if (o.accessoire === 'pochette') s += '<path d="M22,-80 L42,-80 L38,-68 L32,-74 L26,-68 Z" fill="#f7f3ea"/>';
  if (o.accessoire === 'chaine') s += '<path d="M2,-30 Q22,-12 40,-34" fill="none" stroke="#e2ba5c" stroke-width="1.8"/>';
  if (o.accessoire === 'broche') s += '<path d="M-31,-76 L-41,-62 L-21,-62 Z" fill="#e2ba5c" stroke="#77592a" stroke-width=".8"/>';
  /* cou et tête */
  s += '<rect x="-11" y="-136" width="22" height="18" fill="' + peau + '"/><rect x="-11" y="-126" width="22" height="6" fill="#00000022"/>' +
    '<rect x="-36" y="-206" width="72" height="72" rx="19" fill="' + peau + '"/>';
  /* cheveux devant */
  if (o.coiffure === 'chignon' || o.coiffure === 'queue')
    s += '<path d="M-38,-170 Q-42,-212 0,-214 Q42,-212 38,-170 L38,-184 Q22,-203 2,-200 Q-22,-198 -38,-178 Z" fill="' + ch + '"/>';
  if (o.coiffure === 'carre')
    s += '<path d="M-40,-150 Q-46,-214 0,-216 Q46,-214 40,-150 L36,-150 L36,-182 Q18,-204 -6,-200 Q-28,-196 -36,-176 L-36,-150 Z" fill="' + ch + '"/>';
  if (o.coiffure === 'plaque')
    s += '<path d="M-38,-176 Q-40,-212 2,-214 Q42,-212 38,-176 L38,-190 Q10,-204 -22,-198 Q-34,-194 -38,-184 Z" fill="' + ch + '"/><path d="M-20,-198 Q0,-206 30,-196" fill="none" stroke="#ffffff22" stroke-width="2"/>';
  if (o.coiffure === 'court')
    s += '<path d="M-38,-172 Q-40,-212 0,-214 Q40,-212 38,-172 L38,-188 Q20,-200 0,-199 Q-20,-200 -38,-188 Z" fill="' + ch + '"/><rect x="-38" y="-188" width="6" height="26" fill="' + ch + '"/><rect x="32" y="-188" width="6" height="26" fill="' + ch + '"/>';
  /* visage */
  s += '<ellipse cx="-13" cy="-170" rx="4" ry="5.6" fill="#1a1208"/><ellipse cx="13" cy="-170" rx="4" ry="5.6" fill="#1a1208"/>' +
    '<path d="M-19,-181 L-8,-182 M8,-182 L19,-181" stroke="' + (o.sourcils || ch) + '" stroke-width="2.4" stroke-linecap="round"/>' +
    '<path d="M-10,-151 Q0,-144 10,-151" fill="none" stroke="#3a1a14" stroke-width="2.6" stroke-linecap="round"/>';
  if (o.lunettes) s += '<circle cx="-13" cy="-170" r="10" fill="none" stroke="#e2ba5c" stroke-width="2"/><circle cx="13" cy="-170" r="10" fill="none" stroke="#e2ba5c" stroke-width="2"/><line x1="-3" y1="-170" x2="3" y2="-170" stroke="#e2ba5c" stroke-width="2"/>';
  if (o.moustache) s += '<path d="M-12,-157 Q-6,-162 0,-158 Q6,-162 12,-157 Q6,-154 0,-156 Q-6,-154 -12,-157 Z" fill="' + ch + '"/>';
  if (o.boucles) s += '<circle cx="-37" cy="-158" r="3" fill="#e2ba5c"/><circle cx="37" cy="-158" r="3" fill="#e2ba5c"/>';
  return s;
}

function salle(e) {
  e = e || {};
  var J = e.joueurs || JOUEURS, s = mur(e) + sol(e), i, g;
  /* joueurs du fond et maîtresse de jeu, derrière la table */
  for (i = 1; i <= 2; i++) s += avatarFace(SIEGES[i], J[i] || { vide: 1 });
  var v = {}; for (var c in (e.maitre || VICTORIA)) v[c] = (e.maitre || VICTORIA)[c];
  if (e.designe === 0) v.brasG = 34; if (e.designe === 1) v.brasG = 62; if (e.designe === 2) v.brasD = 62; if (e.designe === 3) v.brasD = 34;
  if (!e.sansMaitre) s += '<g transform="translate(' + VIC.x + ' ' + VIC.y + ') scale(1.04)">' + maitre(v) + '</g>';
  s += table(e);
  s += '<ellipse cx="800" cy="592" rx="580" ry="240" fill="url(#gLueur)" opacity=".42"/>';
  (e.halos || []).forEach(function (n) { g = SIEGES[n]; s += '<ellipse cx="' + g.cx + '" cy="' + g.cy + '" rx="150" ry="66" fill="url(#gHalo)"/><ellipse cx="' + g.x + '" cy="' + g.y + '" rx="120" ry="46" fill="none" stroke="#ffe2a0" stroke-width="3" opacity=".8"/>'; });
  /* mains posées, faces cachées (jamais de face pour les cartes des autres) */
  var mains = e.mains || [0, 5, 5, 5];
  for (i = 0; i < 4; i++) {
    g = SIEGES[i];
    for (var n = 0; n < (mains[i] || 0); n++) {
      var d = n - ((mains[i] - 1) / 2);
      s += cartePlate(g.mx + d * 17 * (g.dos ? 1 : 1), g.my + Math.abs(d) * 1.5, { rot: d * 7 });
    }
  }
  /* cartes jouées : cachées, sauf celles qu'un défi a révélées */
  var jouees = e.jouees || [[], [], [], []];
  for (i = 0; i < 4; i++) {
    g = SIEGES[i];
    (jouees[i] || []).forEach(function (cj, n) {
      s += cartePlate(g.cx + n * 9 - 9, g.cy - n * 3, { face: cj && cj.v, rge: cj && cj.rge, rot: (n - 1) * 5 });
    });
  }
  if (e.cible !== undefined && e.cible !== null) { g = SIEGES[e.cible]; s += '<rect x="' + (g.cx - 40) + '" y="' + (g.cy - 24) + '" width="80" height="48" rx="8" fill="none" stroke="#ffe2a0" stroke-width="3" opacity=".9"/>'; }
  if (e.centre) s += cartePlate(CENTRE.x, CENTRE.y, { g: 1, lueur: 1, face: e.centre.v, rge: e.centre.rge });
  /* joueurs de devant, vus de dos */
  s += avatarDos(SIEGES[0], J[0] || { vide: 1 }) + avatarDos(SIEGES[3], J[3] || { vide: 1 });
  s += '<rect x="0" y="0" width="1600" height="900" fill="url(#gVignette)"/>';
  if (e.sombre) s += '<rect x="0" y="0" width="1600" height="900" fill="#050406" opacity="' + e.sombre + '"/>';
  if (e.dore) s += '<rect x="0" y="0" width="1600" height="900" fill="#e2ba5c" opacity=".07"/>';
  return s;
}

/* Vue d'approche : la table aperçue depuis l'entrée du salon, avec l'enseigne, le lutrin et les jalons dorés. */
function loin(e) {
  var s = '<rect x="0" y="0" width="1600" height="900" fill="#0a090c"/>' +
    '<g transform="translate(800 150) scale(.56) translate(-800 0)"><svg x="0" y="0" width="1600" height="900" viewBox="0 0 1600 900" overflow="hidden">' + salle(e) + '</svg></g>';
  /* murs latéraux et portique */
  [[0, 352], [1248, 352]].forEach(function (m) {
    s += '<rect x="' + m[0] + '" y="0" width="' + m[1] + '" height="654" fill="url(#gMur)"/><rect x="' + m[0] + '" y="0" width="' + m[1] + '" height="654" fill="#fff" filter="url(#fVeines)" opacity=".28"/>';
  });
  s += '<rect x="60" y="170" width="220" height="420" fill="none" stroke="url(#gLaiton)" stroke-width="3"/><rect x="1320" y="170" width="220" height="420" fill="none" stroke="url(#gLaiton)" stroke-width="3"/>' +
    applique(170, 330) + applique(1430, 330) +
    '<rect x="308" y="150" width="44" height="504" fill="url(#gIvoire)"/><rect x="1248" y="150" width="44" height="504" fill="url(#gIvoire)"/>' +
    '<rect x="300" y="150" width="60" height="14" fill="url(#gLaiton)"/><rect x="1240" y="150" width="60" height="14" fill="url(#gLaiton)"/>' +
    '<rect x="300" y="636" width="60" height="18" fill="url(#gLaiton)"/><rect x="1240" y="636" width="60" height="18" fill="url(#gLaiton)"/>' +
    '<rect x="0" y="0" width="1600" height="150" fill="#08070a"/><rect x="0" y="144" width="1600" height="6" fill="url(#gLaitonH)"/>' +
    '<rect x="0" y="58" width="1600" height="2" fill="#b89452" opacity=".6"/><rect x="0" y="66" width="1600" height="1" fill="#b89452" opacity=".4"/>' + [120, 290, 460, 1140, 1310, 1480].map(function (x) { return gradin(x, 104, 16); }).join('') +
    '<rect x="560" y="150" width="480" height="58" fill="#0c0b0f" stroke="url(#gLaiton)" stroke-width="3"/>' +
    '<text x="800" y="190" text-anchor="middle" font-family="' + POLICE_T + '" font-weight="700" font-size="30" letter-spacing="9" fill="#e2ba5c">SALON DES CARTES</text>';
  /* sol du premier plan et jalons */
  s += '<rect x="0" y="654" width="1600" height="246" fill="url(#gSol)"/><rect x="0" y="654" width="1600" height="246" fill="#fff" filter="url(#fVeines)" opacity=".16"/>' +
    '<rect x="0" y="654" width="1600" height="3" fill="#b89452" opacity=".7"/>';
  for (var i = -5; i <= 5; i++) s += '<line x1="' + (800 + i * 150) + '" y1="654" x2="' + (800 + i * 330) + '" y2="900" stroke="#b89452" stroke-width="1.5" opacity=".24"/>';
  [[870, 30], [806, 22], [756, 16], [716, 12], [686, 9]].forEach(function (j, n) {
    s += '<ellipse cx="800" cy="' + j[0] + '" rx="' + (j[1] * 2.6) + '" ry="' + j[1] + '" fill="url(#gHalo)" opacity=".8"/>' +
      '<path d="M800,' + (j[0] - j[1] * .7) + ' L' + (800 + j[1] * 1.5) + ',' + j[0] + ' L800,' + (j[0] + j[1] * .7) + ' L' + (800 - j[1] * 1.5) + ',' + j[0] + ' Z" fill="#e2ba5c" opacity="' + (.95 - n * .1) + '"/>';
  });
  /* lutrin (totem de table) et poteaux à cordon */
  s += '<rect x="1118" y="640" width="150" height="190" fill="#0c0b0f" stroke="url(#gLaiton)" stroke-width="3"/><rect x="1106" y="826" width="174" height="16" fill="url(#gLaiton)"/>' +
    '<rect x="1130" y="654" width="126" height="92" fill="#17141c" stroke="#b89452" stroke-width="1.5"/>' +
    '<text x="1193" y="680" text-anchor="middle" font-family="' + POLICE_T + '" font-weight="700" font-size="15" letter-spacing="3" fill="#e2ba5c">TABLE 1</text>' +
    '<text x="1193" y="706" text-anchor="middle" font-family="' + POLICE_T + '" font-weight="700" font-size="22" fill="#faeed0">2 / 4</text>' +
    '<text x="1193" y="730" text-anchor="middle" font-family="' + POLICE_T + '" font-size="12" letter-spacing="2" fill="#ffbe68">PLACES LIBRES</text>' +
    gradin(1193, 790, 20);
  [[330, 700], [470, 668]].forEach(function (p) {
    s += '<rect x="' + (p[0] - 5) + '" y="' + (p[1] - 110) + '" width="10" height="110" fill="url(#gLaiton)"/><circle cx="' + p[0] + '" cy="' + (p[1] - 114) + '" r="10" fill="url(#gLaiton)"/><ellipse cx="' + p[0] + '" cy="' + p[1] + '" rx="22" ry="7" fill="url(#gLaiton)"/>';
  });
  s += '<path d="M330,596 Q400,640 470,566" fill="none" stroke="#6b1728" stroke-width="9" stroke-linecap="round"/>';
  s += '<rect x="0" y="0" width="1600" height="900" fill="url(#gVignette)"/>';
  if (e.sombre) s += '<rect x="0" y="0" width="1600" height="900" fill="#050406" opacity="' + e.sombre + '"/>';
  return s;
}

function dessiner(svg, e, app) {
  e = e || {};
  svg.setAttribute('viewBox', VB[app || 'pc'].join(' '));
  svg.setAttribute('preserveAspectRatio', 'xMidYMid slice');
  svg.innerHTML = defs(e) + (e.vue === 'loin' ? loin(e) : salle(e));
}

function pos(x, y, app) { var v = VB[app || 'pc']; return { l: (x - v[0]) / v[2] * 100, t: (y - v[1]) / v[3] * 100 }; }

window.GC = { VB: VB, SIEGES: SIEGES, CENTRE: CENTRE, VIC: VIC, JOUEURS: JOUEURS, VICTORIA: VICTORIA, FEUTRES: FEUTRES, POLICE_T: POLICE_T, POLICE_C: POLICE_C,
  defs: defs, salle: salle, loin: loin, dessiner: dessiner, pos: pos, maitre: maitre, cartePlate: cartePlate, table: table, mur: mur, sol: sol, gradin: gradin, applique: applique };
})();
