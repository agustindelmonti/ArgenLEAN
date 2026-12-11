// Verifica que las reglas JS de site/pages/simuladores.html reproducen los
// teoremas de ArgenLEAN/Model/*.lean. Uso: node tools/test_simuladores.mjs
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import assert from "node:assert/strict";

const page = readFileSync(fileURLToPath(new URL("../site/pages/simuladores.html", import.meta.url)), "utf8");
const src = page.match(/<script id="reglas">([\s\S]*?)<\/script>/)[1];
const R = new Function(src + "\nreturn R;")();

let n = 0;
const t = (name, cond) => { assert.ok(cond, name); n++; };
const range = k => [...Array(k).keys()];

// Mayorias.lean
t("quorum_dip", R.absoluta(R.diputados) === 129);
t("quorum_sen", R.absoluta(R.senadores) === 37);
t("dos_tercios_dip", R.atLeast(R.diputados, 2, 3) === 172);
t("dos_tercios_sen", R.atLeast(R.senadores, 2, 3) === 48);
t("dos_tercios_congreso", R.atLeast(R.congreso, 2, 3) === 220);
t("dos_tercios_dip_spec", range(400).every(v => (2 * 257 <= 3 * v) === (172 <= v)));
t("dos_tercios_sen_spec", range(400).every(v => (2 * 72 <= 3 * v) === (48 <= v)));
t("presentes_mitad", R.minDip("presentes") === 86 && R.minDip("totalidad") === 172);
t("congreso_unido_min", R.minDip("congresoUnido") === 148 && 148 + R.senadores === R.atLeast(R.congreso, 2, 3));
t("diputados_solos_alcanzan", R.atLeast(R.congreso, 2, 3) <= R.diputados);
t("art30 totalidad", R.art30("totalidad", 257, 172, 72, 48) && !R.art30("totalidad", 257, 171, 72, 48));
t("art30 presentes", R.art30("presentes", 129, 86, 37, 25) && !R.art30("presentes", 128, 86, 37, 25));
t("art30 congreso unido", R.art30("congresoUnido", 257, 220, 0, 0) && !R.art30("congresoUnido", 257, 219, 0, 0));

// Veto.lean
t("quorum_justo_dip", R.insistencia(R.absoluta(R.diputados)) === 86);
t("quorum_justo_sen", R.insistencia(R.absoluta(R.senadores)) === 25);
t("cuerpo_completo", R.insistencia(257) === 172 && R.insistencia(72) === 48);
t("bloqueo", 257 - R.insistencia(257) + 1 === 86 && 72 - R.insistencia(72) + 1 === 25);
t("quorum_con_oposicion", 3 * 86 >= 2 * (86 + 43) && 86 + 43 === R.absoluta(257));
t("veto simulador", R.veto(129, 86, 37, 25) && !R.veto(257, 171, 72, 48) && !R.veto(128, 128, 72, 72));

// Leyes.lean
t("a_lo_sumo_tres", R.intervenciones(true) <= 3 && R.intervenciones(false) <= 3);
t("origen_prevalece", ["absoluta", "dosTercios"].every(m => range(80).every(p => range(p + 1).every(v =>
  !R.alcanza(m, v, p) || R.resultado(m, v, p) === "origen"))));
t("dos_tercios_siempre_bastan", ["absoluta", "dosTercios"].every(m => range(80).slice(1).every(p => range(p + 1).every(v =>
  !R.alcanza("dosTercios", v, p) || R.resultado(m, v, p) === "origen"))));
t("empate_gana_origen", R.resultado("dosTercios", 48, 72) === "origen");
t("sin_dos_tercios_gana_revisora", R.resultado("dosTercios", 47, 72) === "revisora");

// DNU.lean
t("treinta_y_seis_senadores", R.subsiste("ambas", 0, 36) === true);
t("treinta_y_cinco_no", R.subsiste("ambas", 0, 35) === false);
t("diputados_umbral", R.subsiste("ambas", 129, 0) && !R.subsiste("ambas", 128, 0));
t("porcentaje", Math.floor(1000 * 36 / R.congreso) === 109);
t("ley_vs_dnu", R.absoluta(257) + R.absoluta(72) === 166 && 4 * 36 < 166);
t("una_camara", R.subsiste("una", 129, 36) && !R.subsiste("una", 0, 36) && !R.subsiste("una", 129, 35));

// Reeleccion.lean
t("tres_seguidos_prohibido", R.legal([true, true, true]) === false);
t("dos_y_vuelve", R.legal([true, true, false, true, true]) === true);
t("diez_periodos_siete", R.maximo(10) === 7);
t("cota_exhaustiva", range(11).every(k => R.maximo(k) === k - Math.floor(k / 3)));
t("patron_optimo", range(31).every(k => R.legal(R.patron(k)) && R.periodos(R.patron(k)) === k - Math.floor(k / 3)));

// Senado.lean
t("total_bancas", R.bancas(24, 0) + R.bancas(0, 24) === R.senadores);
t("barrida_es_dos_tercios", R.bancas(24, 0) === R.atLeast(72, 2, 3));
t("tercio_de_votos_dos_tercios_de_bancas", R.reparto3(34, 33, 33).join() === "2,1,0" && 24 * R.reparto3(34, 33, 33)[0] === 48);
t("tercero_sin_bancas", R.reparto3(34, 33, 33)[2] === 0);
t("minorias_no_bloquean_sin_ausencias", R.bancas(0, 24) < 72 - R.atLeast(72, 2, 3) + 1);
t("reparto3 siempre 3 bancas", range(6).every(a => range(6).every(b => range(6).every(c => R.reparto3(a, b, c).reduce((x, y) => x + y) === 3))));

// Diputados.lean
t("letra_total", R.segunLetra(R.poblacion2022) === 1395);
t("fraccion_real", 5 * 257 < R.segunLetra(R.poblacion2022));
t("habitantes_por_banca", Math.floor(R.poblacion2022 / 257) === 179162);
t("base_implicita", Math.floor(R.poblacion2022 / 179162) === 257);

// Ballotage.lean
t("cuarenta_y_cinco_justo", R.primeraVuelta(4500, 4400, 10000) === false);
t("cuarenta_y_cinco_y_un_poco", R.primeraVuelta(4501, 4400, 10000) === true);
t("cuarenta_diez_justos", R.primeraVuelta(4000, 3000, 10000) === false);
t("cuarenta_diez_y_un_poco", R.primeraVuelta(4000, 2999, 10000) === true);
t("mas_votos_no_basta", R.primeraVuelta(4000, 2900, 10000) && !R.primeraVuelta(4400, 3500, 10000));
t("gana_con_38_por_ciento_de_emitidos", R.primeraVuelta(380, 260, 840) && 100 * 380 < 40 * 1000);
t("historial_consistente", R.historial.every(([, a, b, bal]) => R.primeraVuelta(a, b, 10000) === !bal));
t("margen_2007", R.ganaArt97(4529, 10000) && !R.ganaArt97(4500, 10000));

console.log(`simuladores: ${n} comprobaciones OK`);
