const table_0: array<vec3<f32>, 6> = array<vec3<f32>, 6>(vec3<f32>(-0.66f, 0.24f, 0.48f), vec3<f32>(-0.46f, -0.31f, 0.32f), vec3<f32>(0.62f, 0.28f, 0.44f), vec3<f32>(0.7f, -0.3f, 0.56f), vec3<f32>(-0.17f, 0.43f, 0.24f), vec3<f32>(0.25f, -0.46f, 0.22f));
struct U {
uRes: vec2<f32>,
uTime: f32,
uLoop: f32,
uTravel: f32,
uLevel: f32,
uLow: f32,
uMid: f32,
uHigh: f32,
uDrone: f32,
uPad: f32,
uTexture: f32,
uPhrase: f32,
uHits: f32,
uCue: f32,
uKeys: f32,
uMic: f32,
uEnergy: f32,
uSpace: f32,
uTone: f32,
uSize: f32,
uHue: f32,
uCalm: f32,
uPull: f32,
uArcMid: f32,
uArcWide: f32,
uVar: f32,
uBands: array<f32, 16>,
uKind: array<vec3<f32>, 5>,
uOwn: array<f32, 8>,
uWorld: f32,
uStand: vec4<f32>,
uBend: vec3<f32>,
uTones: array<vec3<f32>, 3>,
uToned: f32,
uMistFrom: f32,
uEdge: f32,
uTouch: vec4<f32>,
uMist: vec4<f32>,
}
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
@group(0) @binding(0)
var<storage> given: U;
var<private> pwPx: f32;
var<private> pwB: bool;
var<private> pwNud: f32;
var<private> pwPhi: f32;
var<private> pwPin: vec2<f32>;
var<private> pwFan: vec2<f32>;
var<private> pwG: vec2<f32>;
var<private> pwM: f32;
var<private> pwJ: f32;
var<private> pwY: f32;
var<private> pwA: f32;
var<private> pwE: f32;
var<private> pwWin: f32;
var<private> pwWide: bool;
var<private> pwPig: array<vec4<f32>, 7>;
var<private> pwZ: array<f32, 7>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e443 = (*p);
(*p) = fract((_e443 * vec2<f32>(105.354f, 406.228f)));
let _e446 = (*p);
let _e447 = (*p);
let _e450 = (*p);
(*p) = (_e450 + vec2(dot(_e446, (_e447 + vec2<f32>(47.04f, 47.04f)))));
let _e454 = (*p)[0u];
let _e456 = (*p)[1u];
return fract((_e454 * _e456));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e443 = (*c);
let _e451 = (*c)[2u];
let _e455 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e443.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e455)) * _e451);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e445 = (*c_1);
let _e450 = (*c_1);
let _e456 = (*c_1)[2u];
let _e458 = (*c_1)[1u];
let _e461 = mix(vec4<f32>(_e445.z, _e445.y, -1f, 0.6666667f), vec4<f32>(_e450.y, _e450.z, 0f, -0.33333334f), vec4(step(_e456, _e458)));
q = _e461;
let _e464 = (*c_1)[0u];
let _e469 = (*c_1)[0u];
let _e474 = q[0u];
let _e475 = (*c_1)[0u];
r = mix(vec4<f32>(_e461.x, _e461.y, _e461.w, _e464), vec4<f32>(_e469, _e461.y, _e461.z, _e461.x), vec4(step(_e474, _e475)));
let _e480 = r[0u];
let _e482 = r[3u];
let _e484 = r[1u];
let _e486 = (_e480 - min(_e482, _e484));
let _e488 = r[2u];
let _e489 = r[3u];
let _e490 = r[1u];
let _e497 = r[0u];
let _e500 = r[0u];
return vec3<f32>(abs((_e488 + ((_e489 - _e490) / ((6f * _e486) + 0.000001f)))), (_e486 / (_e497 + 0.000001f)), _e500);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4357_: bool;
let _e447 = given.uCalm;
let _e448 = (_e447 <= 0f);
phi_4357_ = _e448;
if _e448 {
let _e450 = given.uPull;
phi_4357_ = (_e450 <= 0f);
}
let _e453 = phi_4357_;
if _e453 {
let _e454 = (*c_2);
return _e454;
}
let _e455 = (*c_2);
param = _e455;
let _e456 = gradeToHsv_f((&param));
h = _e456;
let _e458 = given.uArcMid;
let _e460 = given.uArcWide;
let _e462 = h[0u];
let _e470 = h[1u];
let _e473 = h[2u];
param_1 = vec3<f32>(fract((_e458 + (_e460 * sin((6.2831855f * (_e462 - 0.32f)))))), (_e470 * 0.9f), _e473);
let _e475 = gradeToRgb_f((&param_1));
let _e476 = (*c_2);
let _e478 = given.uPull;
(*c_2) = mix(_e476, _e475, vec3(_e478));
let _e481 = (*c_2);
let _e483 = (*c_2);
(*c_2) = mix(_e483, vec3(dot(_e481, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e447));
let _e487 = min(_e447, 0.5f);
let _e488 = (*c_2);
return ((_e488 * (1f - (0.2f * _e487))) + vec3((0.024f * _e487)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e444 = (*turn);
let _e445 = (_e444 * 6.2831855f);
let _e446 = cos(_e445);
let _e447 = (*c_3);
let _e449 = (*c_3);
let _e454 = (*c_3);
return (((_e447 * _e446) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e449) * sin(_e445))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e454)) * (1f - _e446)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e443 = (*c_4);
return dot(_e443, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5407_: f32;
var phi_5408_: vec3<f32>;
var phi_5409_: f32;
let _e447 = (*c_5);
let _e451 = given.uTouch[0u];
(*c_5) = (min(_e447, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e451)));
let _e455 = (*c_5);
let _e458 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e455, vec3((1f + (select(1.1f, 0.7f, (_e458 < 0f)) * _e458)))), vec3<f32>(0f, 0f, 0f));
let _e466 = (*c_5);
param_2 = _e466;
let _e467 = worldLight_f((&param_2));
let _e470 = given.uTouch[3u];
phi_5407_ = _e467;
if (_e470 > 0f) {
let _e472 = (*c_5);
(*c_5) = max((_e472 + vec3((_e470 * (1f - (2f * min(_e467, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e480 = (*c_5);
param_3 = _e480;
let _e481 = worldLight_f((&param_3));
phi_5407_ = _e481;
}
let _e483 = phi_5407_;
let _e485 = given.uToned;
if (_e485 > 0f) {
let _e487 = clamp(_e483, 0f, 1f);
if (_e487 < 0.5f) {
let _e491 = given.uTones[0i];
let _e494 = given.uTones[1i];
phi_5408_ = mix(_e491, _e494, vec3(smoothstep(0f, 0.5f, _e487)));
} else {
let _e500 = given.uTones[1i];
let _e503 = given.uTones[2i];
phi_5408_ = mix(_e500, _e503, vec3(smoothstep(0.5f, 1f, _e487)));
}
let _e508 = phi_5408_;
let _e509 = (*c_5);
(*c_5) = mix(_e509, _e508, vec3(_e485));
}
let _e512 = (*c_5);
param_4 = _e512;
let _e513 = worldLight_f((&param_4));
let _e515 = (*c_5);
let _e518 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e513), _e515, vec3((1f + (select(1.2f, 1f, (_e518 < 0f)) * _e518)))), vec3<f32>(0f, 0f, 0f));
let _e528 = given.uMist[3u];
if (_e528 > 0f) {
let _e531 = (*p_1)[1u];
let _e533 = clamp((0.5f + _e531), 0f, 1f);
let _e535 = given.uMistFrom;
if (_e535 < 0f) {
phi_5409_ = mix(1f, (1f - _e533), -(_e535));
} else {
phi_5409_ = mix(1f, _e533, _e535);
}
let _e542 = phi_5409_;
let _e543 = (*c_5);
let _e545 = given.uMist;
(*c_5) = mix(_e543, _e545.xyz, vec3(clamp((_e528 * mix(1f, (1.4f * _e542), abs(_e535))), 0f, 1f)));
}
let _e554 = (*c_5);
let _e556 = given.uEdge;
let _e557 = (*p_1);
return (_e554 * (1f - (_e556 * smoothstep(0.3f, 1.05f, length((_e557 * vec2<f32>(0.8f, 1.1f)))))));
}
fn pwLine_f(d: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e444 = (*w);
let _e445 = pwPx;
let _e446 = max(_e444, _e445);
let _e447 = (*w);
let _e449 = pwPx;
let _e451 = pwPx;
let _e453 = (*d);
return ((_e447 / _e446) * (1f - smoothstep((_e446 - _e449), (_e446 + _e451), abs(_e453))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_222_: bool;
var phi_229_: bool;
var phi_236_: bool;
let _e444 = (*uv)[0u];
let _e445 = (_e444 < 0f);
phi_222_ = _e445;
if !(_e445) {
let _e447 = (*uv)[0u];
phi_222_ = (_e447 > 1f);
}
let _e450 = phi_222_;
phi_229_ = _e450;
if !(_e450) {
let _e453 = (*uv)[1u];
phi_229_ = (_e453 < 0f);
}
let _e456 = phi_229_;
phi_236_ = _e456;
if !(_e456) {
let _e459 = (*uv)[1u];
phi_236_ = (_e459 > 1f);
}
let _e462 = phi_236_;
if _e462 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e463 = (*uv);
let _e464 = textureSample(uMapT, uMapS, _e463);
return _e464;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e448 = (*p_2);
let _e449 = floor(_e448);
let _e450 = (*p_2);
let _e451 = fract(_e450);
f = ((_e451 * _e451) * (vec2<f32>(3f, 3f) - (_e451 * 2f)));
param_5 = _e449;
let _e456 = hash21_f((&param_5));
param_6 = (_e449 + vec2<f32>(1f, 0f));
let _e458 = hash21_f((&param_6));
let _e460 = f[0u];
param_7 = (_e449 + vec2<f32>(0f, 1f));
let _e463 = hash21_f((&param_7));
param_8 = (_e449 + vec2<f32>(1f, 1f));
let _e465 = hash21_f((&param_8));
let _e466 = f[0u];
let _e469 = f[1u];
return mix(mix(_e456, _e458, _e460), mix(_e463, _e465, _e466), _e469);
}
fn kindColour_f(k: ptr<function, f32>) -> vec3<f32> {
let _e443 = (*k);
(*k) = clamp(_e443, 0f, 4f);
let _e445 = (*k);
let _e447 = i32(floor(_e445));
let _e450 = given.uKind[_e447];
let _e455 = given.uKind[min((_e447 + 1i), 4i)];
let _e456 = (*k);
return mix(_e450, _e455, vec3(fract(_e456)));
}
fn pwSin_f(x: ptr<function, f32>) -> f32 {
let _e443 = (*x);
(*x) = (fract((_e443 + 0.5f)) - 0.5f);
let _e447 = (*x);
let _e448 = (*x);
return (_e447 * (8f - (16f * abs(_e448))));
}
fn pwWash_f(fk: ptr<function, f32>) -> f32 {
var phi_4678_: f32;
let _e443 = pwB;
if _e443 {
let _e444 = (*fk);
let _e446 = pwM;
phi_4678_ = (1f - smoothstep(0.02f, 0.18f, ((6f - _e444) - ((0.465f - _e446) * 14.285714f))));
} else {
let _e452 = pwM;
let _e455 = (*fk);
phi_4678_ = (1f - smoothstep(-0.15f, 0.05f, ((((0.455f - _e452) * 15.748031f) - _e455) - 1f)));
}
let _e461 = phi_4678_;
return _e461;
}
fn pwBox_f(q_1: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
let _e444 = (*q_1);
let _e446 = (*b);
(*q_1) = (abs(_e444) - _e446);
let _e448 = (*q_1);
let _e452 = (*q_1)[0u];
let _e454 = (*q_1)[1u];
return (length(max(_e448, vec2<f32>(0f, 0f))) + min(max(_e452, _e454), 0f));
}
fn pwTurn_f(fk_1: ptr<function, f32>) -> f32 {
var param_9: f32;
var phi_4529_: f32;
let _e444 = (*fk_1);
let _e445 = pwB;
let _e448 = pwNud;
let _e449 = select(0f, _e448, (_e444 == select(5f, 1f, _e445)));
let _e450 = pwB;
if _e450 {
let _e451 = (*fk_1);
let _e456 = (*fk_1);
let _e460 = (*fk_1);
let _e463 = pwPhi;
param_9 = ((0.5f * (7f - _e460)) * _e463);
let _e465 = pwSin_f((&param_9));
phi_4529_ = ((-0.05f + ((select(1f, -1f, (fract((_e451 * 0.5f)) > 0.25f)) * (0.165f - (0.018f * _e456))) * _e465)) + _e449);
} else {
let _e469 = (*fk_1);
let _e471 = pwPhi;
phi_4529_ = fract(((0.358f + ((_e469 + 1f) * _e471)) + (_e449 * 0.16f)));
}
let _e478 = phi_4529_;
return _e478;
}
fn pwSheet_f(k_1: ptr<function, i32>, p_3: ptr<function, vec2<f32>>) -> f32 {
var param_10: f32;
var q_2: vec2<f32>;
var g: vec2<f32>;
var s: vec2<f32>;
var o: vec2<f32>;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var param_20: f32;
var c_6: vec4<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var phi_4572_: f32;
var phi_4573_: f32;
var phi_4574_: f32;
var phi_4577_: f32;
var phi_4578_: f32;
var phi_4579_: f32;
var phi_4596_: f32;
var phi_4580_: f32;
var phi_4622_: f32;
var phi_4612_: f32;
var phi_4584_: f32;
var phi_763_: bool;
var phi_4582_: f32;
var phi_4674_: f32;
var phi_4530_: f32;
var phi_4532_: f32;
var phi_4549_: f32;
var phi_4533_: f32;
var phi_4534_: f32;
var phi_4535_: f32;
var phi_4536_: f32;
var phi_4537_: f32;
var phi_4538_: f32;
var phi_4545_: f32;
var phi_4659_: f32;
var phi_4555_: f32;
var phi_4557_: f32;
var phi_4558_: vec4<f32>;
var phi_4559_: vec4<f32>;
var phi_4560_: vec4<f32>;
var phi_4561_: vec4<f32>;
var phi_4562_: f32;
var phi_1270_: bool;
var phi_1271_: bool;
var phi_1290_: bool;
var phi_1302_: bool;
var phi_1303_: bool;
var phi_4585_: f32;
var phi_4644_: f32;
var phi_4629_: f32;
var phi_4619_: f32;
var phi_4609_: f32;
var phi_4591_: f32;
var phi_4581_: f32;
var phi_4639_: f32;
var phi_4669_: f32;
var phi_4640_: f32;
var phi_4670_: f32;
var phi_4673_: f32;
let _e462 = (*k_1);
let _e463 = f32(_e462);
let _e464 = (6f - _e463);
param_10 = _e463;
let _e465 = pwTurn_f((&param_10));
let _e466 = (*p_3);
let _e467 = pwPin;
let _e469 = pwFan;
let _e471 = ((_e466 - _e467) - (_e469 * _e463));
q_2 = _e471;
let _e472 = pwB;
if _e472 {
let _e474 = q_2[1u];
let _e476 = q_2[0u];
pwG = ((_e471 + (vec2<f32>(_e474, -(_e476)) * _e465)) * inverseSqrt((1f + (_e465 * _e465))));
let _e485 = pwG;
g = _e485;
let _e486 = abs(_e485);
s = _e486;
let _e488 = s[0u];
let _e490 = s[1u];
let _e491 = min(_e488, _e490);
let _e492 = s[0u];
let _e493 = s[1u];
if (_e492 > _e493) {
let _e496 = g[1u];
phi_4572_ = _e496;
} else {
let _e498 = g[0u];
phi_4572_ = _e498;
}
let _e500 = phi_4572_;
let _e501 = s[0u];
let _e502 = s[1u];
pwM = max(_e501, _e502);
let _e506 = given.uOwn[2i];
let _e507 = (_e506 > 0f);
if _e507 {
let _e508 = pwM;
pwM = mix(_e508, (length(_e485) * 0.97f), _e506);
}
let _e512 = (_e506 < 0f);
if _e512 {
let _e513 = pwM;
let _e514 = pwM;
let _e515 = s[0u];
let _e516 = s[1u];
pwM = mix(_e513, max(_e514, ((_e515 + _e516) * 0.72f)), -(_e506));
}
let _e522 = pwM;
let _e524 = ((0.465f - _e522) * 14.285714f);
pwJ = max(floor(_e524), 0f);
let _e527 = pwJ;
pwY = (((_e524 - _e527) - 0.5f) * 0.07f);
pwA = _e500;
let _e532 = abs((_e485 - vec2<f32>(0.021f, -0.017f)));
o = _e532;
let _e534 = o[0u];
let _e536 = o[1u];
let _e537 = max(_e534, _e536);
phi_4573_ = _e537;
if _e507 {
phi_4573_ = mix(_e537, (length(_e532) * 0.97f), _e506);
}
let _e542 = phi_4573_;
phi_4574_ = _e542;
if _e512 {
let _e543 = o[0u];
let _e544 = o[1u];
phi_4574_ = mix(_e542, max(_e542, ((_e543 + _e544) * 0.72f)), -(_e506));
}
let _e551 = phi_4574_;
param_11 = ((_e500 * 7.3f) + (_e464 * 0.37f));
let _e558 = pwSin_f((&param_11));
param_12 = (_e500 * 4.1f);
let _e562 = pwSin_f((&param_12));
param_13 = ((_e500 * 19f) + (0.3f * _e562));
let _e565 = pwSin_f((&param_13));
let _e567 = (((_e551 - 0.478f) - (0.005f * _e464)) + ((0.0016f * _e558) * _e565));
let _e569 = (0.395f - (0.07f * _e464));
let _e572 = (fract((_e491 * 22f)) - 0.5f);
let _e573 = (*k_1);
let _e575 = (*k_1);
if ((_e573 == 5i) || (_e575 == 3i)) {
phi_4577_ = (((0.028f * _e572) * _e572) - 0.004f);
} else {
param_14 = (_e491 * 13f);
let _e582 = pwSin_f((&param_14));
phi_4577_ = (0.001f * _e582);
}
let _e585 = phi_4577_;
let _e586 = (*k_1);
if (_e586 > 1i) {
let _e588 = pwM;
phi_4578_ = (_e588 - _e569);
} else {
phi_4578_ = 1f;
}
let _e591 = phi_4578_;
pwE = _e591;
let _e592 = (*k_1);
if (_e592 > 1i) {
let _e594 = pwM;
phi_4579_ = ((_e594 - _e569) - _e585);
} else {
phi_4579_ = 1f;
}
let _e598 = phi_4579_;
let _e599 = (*k_1);
phi_4596_ = _e598;
if (_e599 == 4i) {
phi_4596_ = min(_e598, (length((_e486 - vec2(_e569))) - 0.026f));
}
let _e607 = phi_4596_;
let _e608 = pwJ;
let _e610 = (0.43f - (0.07f * _e608));
let _e611 = s[0u];
let _e612 = s[1u];
if (_e611 > _e612) {
let _e615 = g[0u];
phi_4580_ = (_e500 * sign(_e615));
} else {
let _e620 = g[1u];
phi_4580_ = (-(_e500) * sign(_e620));
}
let _e624 = phi_4580_;
let _e631 = pwJ;
phi_4622_ = ((0.03f * _e610) + 0.0015f);
phi_4612_ = abs((_e624 - (0.58f * _e610)));
phi_4584_ = (0.3f * _e610);
if (_e631 < 0.5f) {
let _e633 = pwY;
pwY = (_e633 - 0.011f);
let _e642 = pwWin;
phi_4622_ = (0.013f * _e642);
phi_4612_ = abs((_e500 - (0.2f * clamp((floor((_e500 * 5f)) + 0.5f), -1.5f, 1.5f))));
phi_4584_ = 0.072f;
}
let _e645 = phi_4622_;
let _e647 = phi_4612_;
let _e649 = phi_4584_;
let _e650 = pwJ;
let _e652 = (_e650 > (6.1f - _e463));
phi_763_ = _e652;
if !(_e652) {
let _e654 = pwJ;
let _e656 = (*k_1);
phi_763_ = ((_e654 < 0.5f) && (_e656 < 6i));
}
let _e660 = phi_763_;
let _e661 = pwJ;
phi_4582_ = _e649;
if (_e660 || (_e661 > 4.5f)) {
phi_4582_ = -1f;
}
let _e665 = phi_4582_;
let _e666 = (*k_1);
let _e668 = pwM;
if ((_e666 <= 1i) && (_e668 < 0.115f)) {
let _e671 = s[0u];
let _e672 = s[1u];
let _e676 = s[0u];
let _e677 = s[1u];
let _e680 = (*k_1);
if (_e680 == 0i) {
let _e682 = pwPhi;
param_15 = (0.5f * _e682);
let _e684 = pwSin_f((&param_15));
phi_4674_ = (0.06f * abs(_e684));
} else {
phi_4674_ = 0f;
}
let _e688 = phi_4674_;
return max(_e567, -(max((abs((_e671 - _e672)) - 0.058f), (abs((((_e676 + _e677) - 0.085f) - _e688)) - 0.012f))));
}
phi_4644_ = _e567;
phi_4629_ = 0f;
phi_4619_ = _e645;
phi_4609_ = _e647;
phi_4591_ = _e607;
phi_4581_ = _e665;
} else {
let _e695 = length(_e471);
let _e697 = q_2[1u];
let _e699 = q_2[0u];
let _e705 = fract((((atan2(_e697, (_e699 + 0.0000137f)) * 0.15915494f) - _e465) + 0.5f));
let _e706 = (_e705 - 0.5f);
let _e712 = abs(((fract((_e706 + (0.31f * _e463))) * 2f) - 1f));
param_16 = (_e705 + -0.25f);
let _e714 = pwSin_f((&param_16));
param_17 = _e706;
let _e715 = pwSin_f((&param_17));
pwG = (vec2<f32>(_e714, _e715) * _e695);
let _e720 = given.uOwn[2i];
phi_4532_ = _e695;
if (_e720 > 0f) {
let _e723 = (*k_1);
if (_e723 == 6i) {
phi_4530_ = 5f;
} else {
let _e725 = (*k_1);
phi_4530_ = (8f + f32((_e725 - (i32(floor((f32(_e725) / f32(3i)))) * 3i))));
}
let _e736 = phi_4530_;
phi_4532_ = (_e695 * (1f + ((_e720 * (0.26f - (0.3f * abs(cos(((3.1415927f * _e706) * _e736)))))) * smoothstep(0f, 0.06f, _e695))));
}
let _e748 = phi_4532_;
phi_4549_ = _e748;
if (_e720 < 0f) {
let _e753 = (fract(((_e706 * 6f) + 0.5f)) - 0.5f);
phi_4549_ = (_e748 * mix(1f, (1.07f * cos((_e753 * 1.0471976f))), -(_e720)));
}
let _e762 = phi_4549_;
let _e763 = (0.0635f * _e463);
let _e764 = (0.455f - _e763);
let _e765 = (*k_1);
if (_e765 == 1i) {
phi_4535_ = 36f;
} else {
let _e767 = (*k_1);
if (_e767 == 3i) {
phi_4534_ = 18f;
} else {
let _e769 = (*k_1);
if (_e769 == 5i) {
phi_4533_ = 30f;
} else {
let _e771 = (*k_1);
phi_4533_ = select(1f, 8f, (_e771 == 6i));
}
let _e775 = phi_4533_;
phi_4534_ = _e775;
}
let _e777 = phi_4534_;
phi_4535_ = _e777;
}
let _e779 = phi_4535_;
let _e783 = (fract(((_e706 * _e779) + 0.5f)) - 0.5f);
let _e784 = (*k_1);
if (_e784 == 1i) {
phi_4538_ = 0.034f;
} else {
let _e786 = (*k_1);
if (_e786 == 3i) {
phi_4537_ = 0.052f;
} else {
let _e788 = (*k_1);
if (_e788 == 5i) {
phi_4536_ = 0.026f;
} else {
let _e790 = (*k_1);
phi_4536_ = select(0f, 0.062f, (_e790 == 6i));
}
let _e794 = phi_4536_;
phi_4537_ = _e794;
}
let _e796 = phi_4537_;
phi_4538_ = _e796;
}
let _e798 = phi_4538_;
let _e799 = (*k_1);
let _e801 = (*k_1);
phi_4545_ = _e764;
if ((_e799 > 0i) && (_e801 < 6i)) {
let _e805 = (2f * _e712);
phi_4545_ = (_e764 + ((0.032f * _e764) * (1f - ((_e805 * _e712) * (3f - _e805)))));
}
let _e813 = phi_4545_;
param_18 = ((_e706 * 7f) + (_e463 * 0.3f));
let _e817 = pwSin_f((&param_18));
param_19 = (_e706 * 11f);
let _e821 = pwSin_f((&param_19));
param_20 = ((_e706 * 29f) + (0.4f * _e821));
let _e824 = pwSin_f((&param_20));
let _e826 = (_e813 + ((0.0013f * _e817) * _e824));
let _e830 = ((_e762 - _e826) + ((_e798 * _e783) * _e783));
pwE = (_e826 - _e762);
pwM = _e762;
pwA = _e706;
let _e832 = abs(_e706);
let _e836 = (*k_1);
let _e838 = (*k_1);
phi_4659_ = _e830;
if ((_e836 == 2i) || (_e838 == 4i)) {
phi_4659_ = min(_e830, max(((((0.5f - _e832) * 6.2831855f) * _e762) - (0.16f * ((_e826 + 0.05f) - _e762))), ((_e826 - 0.02f) - _e762)));
}
let _e850 = phi_4659_;
let _e855 = ((0.235f + (0.011f * _e463)) * _e762);
let _e858 = (*k_1);
if (_e858 == 0i) {
phi_4555_ = 0.362f;
} else {
phi_4555_ = (0.431f - _e763);
}
let _e862 = phi_4555_;
let _e867 = ((0.455f - _e762) * 15.748031f);
pwJ = clamp(floor(_e867), 0f, 6f);
let _e870 = pwJ;
pwY = (((_e867 - _e870) - 0.5f) * 0.0635f);
let _e874 = pwJ;
if (_e874 < 0.5f) {
let _e876 = pwWin;
phi_4561_ = vec4<f32>(16f, 0.052f, (0.0125f * _e876), 0f);
} else {
let _e879 = pwJ;
if (_e879 < 1.5f) {
phi_4560_ = vec4<f32>((19f - _e463), 0.0056f, 0.0125f, 0.002f);
} else {
let _e883 = pwJ;
if (_e883 < 2.5f) {
let _e885 = (*k_1);
phi_4559_ = vec4<f32>(select(13f, 14f, (_e885 == 2i)), 0f, 0f, (0.0105f + (0.0012f * _e463)));
} else {
let _e891 = pwJ;
if (_e891 < 3.5f) {
let _e893 = (*k_1);
if (_e893 == 3i) {
phi_4557_ = 4f;
} else {
let _e895 = (*k_1);
phi_4557_ = select(3f, 5f, (_e895 == 2i));
}
let _e899 = phi_4557_;
let _e900 = (*k_1);
phi_4558_ = vec4<f32>(_e899, select(0.08f, 0.33f, (_e900 == 3i)), 0.0035f, 0.006f);
} else {
let _e904 = pwJ;
phi_4558_ = select(vec4<f32>(1f, 0f, 0f, 0.0205f), vec4<f32>(12f, 0f, 0.008f, 0.005f), vec4((_e904 < 4.5f)));
}
let _e909 = phi_4558_;
phi_4559_ = _e909;
}
let _e911 = phi_4559_;
phi_4560_ = _e911;
}
let _e913 = phi_4560_;
phi_4561_ = _e913;
}
let _e915 = phi_4561_;
c_6 = _e915;
let _e916 = pwJ;
let _e918 = pwJ;
let _e921 = (*k_1);
if (((_e916 > 2.5f) && (_e918 < 3.5f)) && (_e921 == 3i)) {
phi_4562_ = 0.125f;
} else {
let _e924 = pwJ;
phi_4562_ = select(0f, 0.5f, (_e924 > 4.5f));
}
let _e928 = phi_4562_;
let _e929 = (_e706 + _e928);
let _e931 = c_6[0u];
let _e935 = (fract(((_e929 * _e931) + 0.5f)) - 0.5f);
let _e937 = c_6[0u];
let _e942 = c_6[1u];
let _e944 = c_6[2u];
let _e946 = c_6[3u];
let _e947 = c_6[0u];
let _e955 = pwJ;
let _e957 = (_e463 > (_e955 + 0.1f));
phi_1271_ = _e957;
if !(_e957) {
let _e959 = pwJ;
let _e960 = (_e959 > 3.5f);
phi_1270_ = _e960;
if _e960 {
let _e961 = pwJ;
phi_1270_ = (_e463 < (_e961 - 0.1f));
}
let _e965 = phi_1270_;
phi_1271_ = _e965;
}
let _e967 = phi_1271_;
let _e968 = pwJ;
let _e970 = (_e967 || (_e968 > 5.5f));
phi_1303_ = _e970;
if !(_e970) {
let _e972 = pwJ;
let _e974 = pwJ;
let _e976 = ((_e972 > 0.5f) && (_e974 < 4.6f));
phi_1290_ = _e976;
if _e976 {
let _e977 = c_6[0u];
phi_1290_ = (_e977 > 6f);
}
let _e980 = phi_1290_;
phi_1302_ = _e980;
if _e980 {
phi_1302_ = (((abs((fract(((_e929 - (_e935 / _e947)) + 0.5f)) - 0.5f)) * 6.2831855f) * _e762) < (_e855 + 0.035f));
}
let _e985 = phi_1302_;
phi_1303_ = _e985;
}
let _e987 = phi_1303_;
phi_4585_ = _e942;
if _e987 {
phi_4585_ = -1f;
}
let _e989 = phi_4585_;
phi_4644_ = _e850;
phi_4629_ = _e946;
phi_4619_ = _e944;
phi_4609_ = (((abs(_e935) / _e937) * 6.2831855f) * _e762);
phi_4591_ = max((((_e832 * 6.2831855f) * _e762) - _e855), max((0.032f - _e762), (_e762 - _e862)));
phi_4581_ = _e989;
}
let _e991 = phi_4644_;
let _e993 = phi_4629_;
let _e995 = phi_4619_;
let _e997 = phi_4609_;
let _e999 = phi_4591_;
let _e1001 = phi_4581_;
phi_4639_ = _e999;
if (_e1001 >= 0f) {
let _e1003 = pwY;
param_21 = vec2<f32>(_e997, _e1003);
param_22 = vec2<f32>(_e1001, _e995);
let _e1006 = pwBox_f((&param_21), (&param_22));
phi_4639_ = min(_e999, (_e1006 - _e993));
}
let _e1010 = phi_4639_;
let _e1013 = given.uOwn[6i];
phi_4669_ = _e1010;
if (_e1013 < 0f) {
let _e1017 = pwB;
let _e1018 = (*k_1);
let _e1021 = pwE;
phi_4669_ = min((_e1010 - (0.3f * _e1013)), select(9f, _e1021, (_e1017 && (_e1018 > 1i))));
}
let _e1025 = phi_4669_;
phi_4673_ = _e1025;
if (_e1013 > 0f) {
let _e1027 = pwM;
let _e1028 = (_e1027 * 21.73913f);
let _e1029 = floor(_e1028);
let _e1033 = (_e1029 + 0.5f);
let _e1034 = (_e1033 * 0.046f);
let _e1040 = max((floor((_e1033 * 3.1415927f)) * 2f), 4f);
let _e1041 = pwB;
if _e1041 {
let _e1043 = pwG[1u];
let _e1045 = pwG[0u];
phi_4640_ = (atan2(_e1043, (_e1045 + 0.0000137f)) * 0.15915494f);
} else {
let _e1049 = pwA;
phi_4640_ = _e1049;
}
let _e1051 = phi_4640_;
let _e1056 = (_e1029 - (floor((_e1029 / 2f)) * 2f));
let _e1077 = pwB;
let _e1078 = (*k_1);
let _e1081 = pwE;
phi_4670_ = ((length((vec2<f32>((((abs((fract(((_e1051 * _e1040) + (0.5f * _e1056))) - 0.5f)) / _e1040) * 6.2831855f) * _e1034), (((_e1028 - _e1029) - 0.5f) * 0.046f)) * select(vec2<f32>(1.6f, 0.85f), vec2<f32>(1f, 1f), vec2((_e1056 > 0.5f))))) - (0.0165f * _e1013)) - (0.004f * (_e1013 - 1f)));
if (_e1034 < 0.05f) {
phi_4670_ = 1f;
}
let _e1087 = phi_4670_;
phi_4673_ = min(_e1025, max(_e1087, (0.014f - min(-(_e991), select(1f, _e1081, (_e1077 && (_e1078 > 1i)))))));
}
let _e1091 = phi_4673_;
return max(_e991, -(_e1091));
}
fn pwD_f(k_2: ptr<function, i32>, p_4: ptr<function, vec2<f32>>) -> f32 {
var q_3: vec2<f32>;
var param_23: i32;
var param_24: vec2<f32>;
var phi_4675_: f32;
var phi_4676_: f32;
var phi_4677_: f32;
let _e447 = (*k_2);
let _e448 = f32(_e447);
let _e449 = pwWide;
phi_4676_ = -1f;
if _e449 {
let _e450 = (*p_4);
let _e451 = pwPin;
let _e453 = pwFan;
let _e455 = ((_e450 - _e451) - (_e453 * _e448));
q_3 = _e455;
let _e456 = pwB;
if _e456 {
let _e458 = q_3[0u];
let _e461 = q_3[1u];
phi_4675_ = (max(abs(_e458), abs(_e461)) - 0.58f);
} else {
phi_4675_ = ((length(_e455) - (1.12f * (0.455f - (0.0635f * _e448)))) - 0.02f);
}
let _e472 = phi_4675_;
phi_4676_ = _e472;
}
let _e474 = phi_4676_;
if (_e474 > 0f) {
pwE = -0.1f;
pwJ = 0f;
pwY = 0f;
pwM = 0.6f;
pwA = 0f;
let _e476 = (*p_4);
pwG = _e476;
let _e477 = pwB;
phi_4677_ = (_e474 + select(0.03f, 0.06f, _e477));
} else {
let _e480 = (*k_2);
param_23 = _e480;
let _e481 = (*p_4);
param_24 = _e481;
let _e482 = pwSheet_f((&param_23), (&param_24));
phi_4677_ = _e482;
}
let _e484 = phi_4677_;
return _e484;
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var p0_: vec2<f32>;
var v: vec2<f32>;
var id: vec2<f32>;
var param_25: vec2<f32>;
var hv: vec2<f32>;
var b_1: vec4<f32>;
var w_1: vec3<f32>;
var q0_: vec2<f32>;
var qw: vec2<f32>;
var param_26: f32;
var param_27: f32;
var dG: vec2<f32>;
var param_28: i32;
var param_29: vec2<f32>;
var pg: vec4<f32>;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: vec2<f32>;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var param_41: vec2<f32>;
var param_42: vec2<f32>;
var param_43: vec2<f32>;
var m: vec4<f32>;
var param_44: vec2<f32>;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var m_1: vec4<f32>;
var param_64: vec2<f32>;
var param_65: f32;
var param_66: f32;
var param_67: i32;
var param_68: vec2<f32>;
var param_69: f32;
var param_70: f32;
var dir: vec2<f32>;
var phi_1557_: bool;
var phi_1565_: bool;
var phi_1572_: bool;
var phi_5172_: f32;
var phi_4985_: f32;
var phi_4682_: f32;
var phi_4681_: f32;
var phi_4680_: f32;
var phi_4679_: i32;
var phi_5251_: f32;
var phi_5250_: f32;
var phi_5249_: f32;
var local: f32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
var phi_5171_: f32;
var phi_4984_: f32;
var phi_4683_: f32;
var phi_4686_: f32;
var phi_4687_: vec2<f32>;
var phi_4688_: f32;
var phi_4689_: i32;
var phi_4690_: bool;
var phi_2364_: bool;
var phi_4693_: i32;
var phi_4922_: i32;
var phi_4893_: f32;
var phi_4697_: bool;
var phi_4692_: i32;
var phi_5107_: f32;
var phi_5034_: f32;
var phi_4833_: f32;
var phi_4815_: f32;
var phi_4794_: f32;
var phi_4774_: vec3<f32>;
var phi_4705_: i32;
var phi_4701_: f32;
var phi_4700_: f32;
var phi_4695_: i32;
var phi_5195_: f32;
var phi_5143_: f32;
var phi_5145_: f32;
var phi_5152_: f32;
var phi_5148_: vec3<f32>;
var phi_5149_: vec3<f32>;
var phi_5180_: vec3<f32>;
var phi_5153_: f32;
var phi_5187_: vec3<f32>;
var phi_5185_: f32;
var phi_5199_: vec3<f32>;
var phi_5369_: f32;
var phi_5315_: f32;
var phi_5303_: f32;
var phi_5291_: f32;
var phi_5266_: i32;
var phi_5265_: f32;
var local_4: f32;
var local_5: f32;
var phi_4702_: bool;
var phi_4792_: f32;
var phi_4703_: i32;
var phi_4706_: vec3<f32>;
var phi_4715_: vec3<f32>;
var phi_4709_: vec3<f32>;
var phi_4710_: vec3<f32>;
var phi_4748_: f32;
var phi_4747_: f32;
var phi_4733_: vec3<f32>;
var phi_4742_: f32;
var phi_4743_: vec3<f32>;
var phi_4877_: f32;
var phi_4746_: vec3<f32>;
var phi_4750_: vec3<f32>;
var phi_4869_: f32;
var phi_4749_: vec3<f32>;
var local_6: f32;
var local_7: vec3<f32>;
var phi_4800_: f32;
var phi_4802_: f32;
var phi_4803_: f32;
var local_8: f32;
var local_9: f32;
var phi_3304_: bool;
var phi_4850_: f32;
var phi_4851_: f32;
var phi_4865_: f32;
var local_10: f32;
var local_11: f32;
var phi_4879_: f32;
var phi_4867_: vec3<f32>;
var phi_4868_: f32;
var phi_4866_: vec3<f32>;
var phi_4880_: bool;
var phi_4949_: bool;
var phi_4940_: i32;
var phi_4945_: i32;
var phi_5051_: f32;
var phi_4950_: f32;
var phi_4943_: i32;
var local_12: f32;
var local_13: f32;
var phi_5394_: f32;
var phi_5353_: f32;
var local_14: f32;
var phi_4957_: f32;
var phi_5004_: f32;
var phi_5007_: f32;
var local_15: f32;
var local_16: f32;
var phi_5086_: vec3<f32>;
var phi_5084_: f32;
var local_17: f32;
var phi_5082_: f32;
var local_18: f32;
var phi_5123_: vec2<f32>;
var phi_5122_: vec3<f32>;
var phi_5121_: i32;
var phi_5124_: f32;
var phi_5137_: f32;
var phi_5397_: vec3<f32>;
var local_19: vec3<f32>;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var local_27: f32;
var local_28: vec3<f32>;
var local_29: i32;
var local_30: f32;
var local_31: f32;
var local_32: f32;
var local_33: i32;
var local_34: f32;
var local_35: f32;
var local_36: f32;
var local_37: f32;
var local_38: vec2<f32>;
var local_39: vec3<f32>;
let _e504 = (*p_5);
p0_ = _e504;
let _e507 = given.uOwn[1i];
let _e508 = (_e507 != 0f);
phi_1557_ = _e508;
if !(_e508) {
let _e512 = given.uOwn[2i];
phi_1557_ = (_e512 != 0f);
}
let _e515 = phi_1557_;
phi_1565_ = _e515;
if !(_e515) {
let _e519 = given.uOwn[7i];
phi_1565_ = (_e519 > 0f);
}
let _e522 = phi_1565_;
phi_1572_ = _e522;
if !(_e522) {
let _e526 = given.uOwn[6i];
phi_1572_ = (_e526 > 0f);
}
let _e529 = phi_1572_;
pwWide = _e529;
let _e532 = given.uOwn[3i];
let _e533 = abs(_e532);
let _e535 = given.uVar;
pwB = (_e535 > 0.5f);
let _e539 = given.uRes[1u];
pwPx = (0.75f / _e539);
let _e542 = given.uTime;
pwPhi = (2f * fract(((_e542 - 103f) * 0.0009259259f)));
let _e548 = given.uCue;
let _e551 = ((4f * _e548) * (1f - _e548));
let _e553 = given.uHits;
let _e555 = (1f - _e553);
pwNud = ((0.1f * _e553) * sin((9.424778f * _e555)));
let _e559 = pwB;
pwPin = select(vec2<f32>(0.17f, -0.1f), vec2<f32>(-0.12f, 0f), vec2(_e559));
let _e562 = pwB;
if !(_e562) {
let _e564 = pwPin;
let _e565 = (*p_5);
let _e566 = pwPin;
(*p_5) = (_e564 + ((_e565 - _e566) * vec2<f32>(0.9259259f, 0.9259259f)));
let _e570 = pwPx;
pwPx = (_e570 * 0.9259259f);
}
pwFan = (vec2<f32>(0.01f, 0.007f) * _e551);
let _e573 = (_e533 > 0f);
if _e573 {
let _e574 = pwPin;
pwPin = mix(_e574, vec2<f32>(0f, 0f), vec2(_e533));
}
let _e579 = given.uOwn[0i];
phi_5172_ = 0f;
phi_4985_ = 9f;
if (_e579 > 0f) {
let _e582 = exp2((1.75f * _e579));
let _e583 = pwB;
let _e588 = (select(1.12f, 1.28f, _e583) + (2.5f * (1f - smoothstep(0f, 0.35f, _e579))));
let _e589 = (*p_5);
let _e590 = pwPin;
v = (((_e589 - _e590) * _e582) / vec2(_e588));
let _e596 = v[1u];
let _e598 = floor((_e596 + 0.5f));
let _e607 = v[0u];
v[0u] = (_e607 + ((0.5f * (_e598 - (floor((_e598 / 2f)) * 2f))) * smoothstep(0.3f, 1f, _e579)));
let _e609 = v[0u];
let _e612 = vec2<f32>(floor((_e609 + 0.5f)), _e598);
id = _e612;
param_25 = (_e612 + vec2<f32>(7f, 7f));
let _e614 = hash21_f((&param_25));
let _e616 = id[0u];
let _e619 = id[1u];
let _e623 = (_e614 * step(0.5f, (abs(_e616) + abs(_e619))));
let _e624 = pwPin;
let _e625 = v;
let _e626 = (_e625 - _e612);
(*p_5) = (_e624 + (_e626 * _e588));
let _e629 = pwPx;
pwPx = (_e629 * _e582);
hv = (vec2<f32>(0.5f, 0.5f) - abs(_e626));
let _e634 = hv[0u];
let _e636 = hv[1u];
let _e639 = pwPhi;
pwPhi = (fract(((0.5f * _e639) + (floor((_e623 * 16f)) * 0.0625f))) * 2f);
phi_5172_ = _e623;
phi_4985_ = (min(_e634, _e636) * _e588);
}
let _e648 = phi_5172_;
let _e650 = phi_4985_;
phi_5171_ = _e648;
phi_4984_ = _e650;
if (_e579 < 0f) {
let _e652 = pwPin;
let _e657 = vec4<f32>(_e652.x, _e652.y, (1f + (0.45f * _e579)), 0f);
b_1 = _e657;
let _e660 = (*p_5);
let _e665 = b_1[2u];
phi_4682_ = 0f;
phi_4681_ = (length((_e660 - _e657.xy)) - (0.55f * _e665));
phi_4680_ = 9f;
phi_4679_ = 0i;
loop {
let _e669 = phi_4682_;
let _e671 = phi_4681_;
let _e673 = phi_4680_;
let _e675 = phi_4679_;
local = _e673;
local_1 = _e671;
local_2 = _e669;
local_3 = _e669;
if (_e675 < 6i) {
let _e678 = table_0[_e675];
let _e681 = (_e678.xy * mix(3f, 1f, smoothstep(0f, 1f, -(_e579))));
let _e684 = table_0[_e675][2u];
let _e685 = pwB;
let _e687 = (_e684 * select(0.92f, 0.78f, _e685));
let _e690 = vec3<f32>(_e681.x, _e681.y, _e687);
w_1 = _e690;
let _e691 = (*p_5);
let _e696 = w_1[2u];
let _e698 = (length((_e691 - _e690.xy)) - (0.55f * _e696));
if (_e698 < _e671) {
b_1 = vec4<f32>(_e681.x, _e681.y, _e687, 0f);
phi_5251_ = f32((_e675 + 1i));
phi_5250_ = _e698;
phi_5249_ = _e671;
} else {
phi_5251_ = _e669;
phi_5250_ = _e671;
phi_5249_ = min(_e673, _e698);
}
let _e705 = phi_5251_;
let _e707 = phi_5250_;
let _e709 = phi_5249_;
local_20 = _e705;
local_21 = _e707;
local_22 = _e709;
continue;
} else {
break;
}
continuing {
let _e1968 = local_20;
phi_4682_ = _e1968;
let _e1971 = local_21;
phi_4681_ = _e1971;
let _e1974 = local_22;
phi_4680_ = _e1974;
phi_4679_ = (_e675 + 1i);
}
}
let _e712 = local;
let _e714 = local_1;
let _e716 = b_1[2u];
let _e719 = local_2;
let _e721 = pwPin;
let _e722 = (*p_5);
let _e723 = b_1;
let _e726 = b_1[2u];
(*p_5) = (_e721 + ((_e722 - _e723.xy) / vec2(_e726)));
let _e730 = b_1[2u];
let _e731 = pwPx;
pwPx = (_e731 / _e730);
let _e733 = pwPhi;
let _e736 = local_3;
pwPhi = (fract(((0.5f * _e733) + (floor((_e736 * 2.2857144f)) * 0.0625f))) * 2f);
phi_5171_ = (_e719 * 0.14285715f);
phi_4984_ = ((_e712 - _e714) / _e716);
}
let _e744 = phi_5171_;
let _e746 = phi_4984_;
if (_e507 > 0f) {
let _e749 = pwB;
let _e752 = pwFan;
pwFan = (_e752 + ((vec2<f32>(0.125f, 0.052f) * _e507) * select(1f, 0.55f, _e749)));
let _e755 = pwB;
let _e758 = pwPin;
pwPin = (_e758 - ((vec2<f32>(0.4f, 0.13f) * _e507) * select(1f, 0.5f, _e755)));
}
if (_e507 < 0f) {
let _e763 = (1f - (_e507 * -0.52f));
let _e765 = pwPin[1u];
let _e767 = (*p_5)[1u];
let _e768 = pwPin[1u];
(*p_5)[1u] = (_e765 + (((_e767 - _e768) - (0.1f * _e507)) / _e763));
let _e774 = pwPx;
pwPx = (_e774 / _e763);
let _e777 = pwFan;
pwFan = (_e777 + (vec2<f32>(0f, 0.145f) * -(_e507)));
}
let _e780 = given.uEnergy;
let _e782 = (0.6f + (0.9f * _e780));
let _e783 = pwB;
let _e786 = given.uSpace;
let _e790 = ((select(0.0055f, 0.0125f, _e783) + (0.004f * _e786)) + (0.01f * _e551));
let _e793 = given.uOwn[7i];
phi_4686_ = _e790;
if (_e793 != 0f) {
if (_e793 > 0f) {
let _e796 = pwB;
phi_4683_ = (1f + (select(8.5f, 4f, _e796) * _e793));
} else {
phi_4683_ = (1f + (0.8f * _e793));
}
let _e803 = phi_4683_;
phi_4686_ = (_e790 * _e803);
}
let _e806 = phi_4686_;
let _e808 = given.uDrone;
let _e810 = clamp((_e808 * _e782), 0f, 1f);
let _e812 = given.uPad;
let _e814 = clamp((_e812 * _e782), 0f, 1f);
let _e816 = given.uTexture;
let _e818 = clamp((_e816 * _e782), 0f, 1f);
let _e820 = given.uPhrase;
let _e822 = clamp((_e820 * _e782), 0f, 1f);
let _e826 = given.uKeys;
let _e828 = given.uMic;
let _e831 = clamp((max(_e826, _e828) * _e782), 0f, 1f);
let _e834 = given.uKind[0i];
let _e836 = mix(vec3<f32>(0.2f, 0.36f, 0.42f), (_e834 * 0.72f), vec3<f32>(0.42f, 0.42f, 0.42f));
let _e840 = vec4<f32>(_e836.x, _e836.y, _e836.z, _e810);
let _e843 = given.uKind[1i];
let _e845 = mix(vec3<f32>(0.5f, 0.38f, 0.46f), (_e843 * 0.72f), vec3<f32>(0.42f, 0.42f, 0.42f));
let _e849 = vec4<f32>(_e845.x, _e845.y, _e845.z, _e814);
let _e852 = given.uKind[2i];
let _e854 = mix(vec3<f32>(0.36f, 0.48f, 0.36f), (_e852 * 0.72f), vec3<f32>(0.42f, 0.42f, 0.42f));
let _e858 = vec4<f32>(_e854.x, _e854.y, _e854.z, _e818);
let _e861 = given.uKind[3i];
let _e863 = mix(vec3<f32>(0.22f, 0.27f, 0.4f), (_e861 * 0.72f), vec3<f32>(0.42f, 0.42f, 0.42f));
let _e867 = vec4<f32>(_e863.x, _e863.y, _e863.z, _e822);
let _e870 = given.uKind[4i];
let _e872 = mix(vec3<f32>(0.72f, 0.55f, 0.28f), (_e870 * 0.72f), vec3<f32>(0.42f, 0.42f, 0.42f));
let _e876 = vec4<f32>(_e872.x, _e872.y, _e872.z, clamp((_e553 * _e782), 0f, 1f));
let _e877 = pwB;
if _e877 {
pwPig = array<vec4<f32>, 7>(vec4<f32>(0.62f, 0.52f, 0.4f, 0f), _e876, _e867, _e858, _e849, _e840, vec4<f32>(0.8f, 0.6f, 0.3f, _e831));
} else {
pwPig = array<vec4<f32>, 7>(vec4<f32>(0.62f, 0.52f, 0.4f, 0f), _e840, _e849, _e858, _e867, _e876, vec4<f32>(0.8f, 0.6f, 0.3f, _e831));
}
let _e882 = (0.006f + _e806);
pwZ[0i] = _e882;
let _e884 = pwB;
let _e888 = (_e882 + (_e806 + (0.02f * select(_e810, 0f, _e884))));
pwZ[1i] = _e888;
let _e890 = pwB;
let _e894 = (_e888 + (_e806 + (0.02f * select(_e814, _e822, _e890))));
pwZ[2i] = _e894;
let _e898 = (_e894 + (_e806 + (0.02f * _e818)));
pwZ[3i] = _e898;
let _e900 = pwB;
let _e904 = (_e898 + (_e806 + (0.02f * select(_e822, _e814, _e900))));
pwZ[4i] = _e904;
let _e906 = pwB;
let _e910 = (_e904 + (_e806 + (0.02f * select(0f, _e810, _e906))));
pwZ[5i] = _e910;
pwZ[6i] = (_e910 + (_e806 + (0.01f * _e831)));
let _e916 = (*p_5);
let _e917 = pwPin;
let _e918 = (_e916 - _e917);
q0_ = _e918;
let _e919 = pwB;
if _e919 {
let _e920 = pwFan;
phi_4687_ = (_e920 * 6f);
} else {
phi_4687_ = vec2<f32>(0f, 0f);
}
let _e923 = phi_4687_;
qw = (_e918 - _e923);
let _e925 = length(_e918);
let _e927 = qw[1u];
let _e929 = qw[0u];
let _e931 = atan2(_e927, (_e929 + 0.0000137f));
let _e932 = (_e931 * 0.15915494f);
let _e934 = q0_[0u];
let _e937 = q0_[1u];
let _e939 = max(abs(_e934), abs(_e937));
param_26 = 0f;
let _e940 = pwTurn_f((&param_26));
let _e947 = pwB;
phi_4688_ = floor(((fract(((_e932 - _e940) + 0.5f)) * 16f) + 0.5f));
if _e947 {
param_27 = 6f;
let _e948 = pwTurn_f((&param_27));
phi_4688_ = floor((fract((_e932 - (_e948 * 0.15915494f))) * 16f));
}
let _e955 = phi_4688_;
let _e956 = i32(_e955);
let _e960 = given.uBands[(_e956 & 15i)];
pwWin = (0.12f + (0.88f * clamp((_e960 * 1.5f), 0f, 1f)));
let _e965 = pwB;
if _e965 {
phi_4689_ = (6i - i32(clamp((((0.465f - _e939) * 14.285714f) - 1f), 0f, 6f)));
} else {
phi_4689_ = i32(clamp((((0.455f - _e925) * 15.748031f) + 1.8f), 0f, 6f));
}
let _e978 = phi_4689_;
let _e979 = pwB;
if _e979 {
phi_4690_ = (_e939 < 0.7f);
} else {
phi_4690_ = (_e925 < 0.53f);
}
let _e983 = phi_4690_;
let _e986 = given.uOwn[4i];
let _e992 = pwWide;
phi_4922_ = (_e978 + 2i);
phi_4893_ = 0f;
phi_4697_ = _e983;
phi_4692_ = _e978;
if _e992 {
let _e993 = pwFan;
let _e994 = pwFan;
let _e996 = pwFan;
let _e997 = pwFan;
let _e1004 = length((_e918 - (_e993 * clamp((dot(_e918, _e994) / max(dot(_e996, _e997), 0.000001f)), 0f, 6f))));
let _e1005 = pwB;
let _e1013 = pwB;
let _e1016 = pwB;
let _e1017 = !(_e1016);
phi_2364_ = _e1017;
if _e1017 {
phi_2364_ = (_e507 == 0f);
}
let _e1020 = phi_2364_;
phi_4693_ = 6i;
if _e1020 {
phi_4693_ = i32(clamp((((0.455f - ((_e925 - 0.04f) * 0.89285713f)) * 15.748031f) + 1f), 0f, 6f));
}
let _e1029 = phi_4693_;
phi_4922_ = 6i;
phi_4893_ = ((((select(1f, 1.6f, _e1005) * 0.56f) + (max(_e793, 0f) * 0.4f)) + 0.1f) - _e1004);
phi_4697_ = (_e1004 < select(0.55f, 0.8f, _e1013));
phi_4692_ = _e1029;
}
let _e1031 = phi_4922_;
let _e1033 = phi_4893_;
let _e1035 = phi_4697_;
let _e1037 = phi_4692_;
let _e1038 = (*p_5);
dG = _e1038;
phi_5107_ = 0f;
phi_5034_ = -1f;
phi_4833_ = _e925;
phi_4815_ = _e932;
phi_4794_ = 1f;
phi_4774_ = vec3<f32>(0f, 0f, 0f);
phi_4705_ = -1i;
phi_4701_ = 0f;
phi_4700_ = 1f;
phi_4695_ = _e1037;
loop {
let _e1040 = phi_5107_;
let _e1042 = phi_5034_;
let _e1044 = phi_4833_;
let _e1046 = phi_4815_;
let _e1048 = phi_4794_;
let _e1050 = phi_4774_;
let _e1052 = phi_4705_;
let _e1054 = phi_4701_;
let _e1056 = phi_4700_;
let _e1058 = phi_4695_;
local_4 = _e1054;
local_5 = _e1056;
local_32 = _e1048;
local_33 = _e1052;
local_6 = _e1056;
local_7 = _e1050;
local_8 = _e1046;
local_9 = _e1044;
local_10 = _e1044;
local_11 = _e1044;
local_12 = _e1040;
local_13 = _e1042;
local_15 = _e1042;
local_17 = _e1042;
local_18 = _e1040;
if (((_e1058 >= 0i) && _e1035) && (_e1056 > (0.004f + (0.05f * max(-(_e986), 0f))))) {
let _e1063 = f32(_e1058);
param_28 = _e1058;
let _e1064 = (*p_5);
param_29 = _e1064;
let _e1065 = pwD_f((&param_28), (&param_29));
let _e1066 = pwPx;
let _e1068 = pwPx;
let _e1071 = (_e1056 * (1f - smoothstep(-(_e1066), _e1068, _e1065)));
phi_5195_ = _e1071;
if (_e986 < 0f) {
phi_5195_ = (_e1071 * (1f + ((0.55f * _e986) * select(1f, 0.6f, (_e1058 == 0i)))));
}
let _e1080 = phi_5195_;
let _e1082 = pwPig[_e1058];
pg = _e1082;
param_30 = _e1063;
let _e1083 = pwWash_f((&param_30));
let _e1084 = pwB;
if _e1084 {
let _e1086 = pg[3u];
phi_5143_ = (0.25f + (0.6f * _e1086));
} else {
phi_5143_ = 0.92f;
}
let _e1090 = phi_5143_;
let _e1091 = pwB;
let _e1094 = pg[3u];
let _e1098 = pwB;
phi_5152_ = mix(_e1090, (select(0.15f, 0.03f, _e1091) + (0.5f * _e1094)), _e1083);
if (_e1058 == select(0i, 6i, _e1098)) {
let _e1101 = pwB;
if _e1101 {
phi_5145_ = 0.03f;
} else {
phi_5145_ = select(0.4f, 0.04f, (_e1083 > 0.5f));
}
let _e1105 = phi_5145_;
phi_5152_ = _e1105;
}
let _e1107 = phi_5152_;
let _e1110 = mix(vec3<f32>(0.925f, 0.88f, 0.785f), vec3<f32>(0.97f, 0.94f, 0.87f), vec3((_e1063 * 0.16666667f)));
phi_5148_ = _e1110;
if ((_e1058 == 1i) || (_e1058 == 3i)) {
phi_5148_ = (_e1110 * vec3<f32>(0.955f, 0.965f, 0.965f));
}
let _e1116 = phi_5148_;
let _e1117 = pwB;
phi_5149_ = _e1116;
if _e1117 {
phi_5149_ = (_e1116 * (0.82f + (0.03f * _e1063)));
}
let _e1122 = phi_5149_;
let _e1124 = pwG[0u];
let _e1127 = pwG[1u];
param_31 = ((_e1127 * 4.9f) + (_e1063 * 0.21f));
let _e1131 = pwSin_f((&param_31));
param_32 = ((_e1124 * 3.7f) + (0.5f * _e1131));
let _e1134 = pwSin_f((&param_32));
let _e1136 = pwG[1u];
let _e1138 = pwG[0u];
param_33 = (_e1138 * 5.7f);
let _e1140 = pwSin_f((&param_33));
param_34 = ((_e1136 * 3.1f) + (0.5f * _e1140));
let _e1143 = pwSin_f((&param_34));
let _e1146 = pwE;
let _e1147 = pwB;
let _e1153 = ((0.88f + ((0.14f * _e1134) * _e1143)) + (0.25f * (1f - smoothstep(0.024f, 0.034f, (_e1146 + select(0f, 0.011f, _e1147))))));
let _e1157 = pwE;
let _e1158 = pwB;
let _e1165 = (_e1122 * mix(vec3<f32>(1f, 1f, 1f), _e1082.xyz, vec3((clamp((_e1107 * _e1153), 0f, 1f) * smoothstep(0.019f, 0.023f, (_e1157 + select(0f, 0.011f, _e1158)))))));
let _e1168 = given.uOwn[5i];
phi_5180_ = _e1165;
if (_e1168 < 0f) {
phi_5180_ = mix(_e1165, _e1122, vec3(-(_e1168)));
}
let _e1174 = phi_5180_;
phi_5187_ = _e1174;
if (_e1168 > 0f) {
let _e1176 = pwB;
if _e1176 {
phi_5153_ = (6f - _e1063);
} else {
phi_5153_ = _e1063;
}
let _e1179 = phi_5153_;
let _e1183 = ((_e1179 + floor((_e744 * 5f))) + 4f);
param_35 = (_e1183 - (floor((_e1183 / 5f)) * 5f));
let _e1188 = kindColour_f((&param_35));
let _e1192 = pg[3u];
let _e1197 = pwB;
phi_5187_ = mix(_e1174, (((_e1188 * (0.86f + (0.14f * _e1153))) * (1f + (0.35f * _e1192))) * select(1f, 1.15f, ((_e1058 == 6i) && !(_e1197)))), vec3(_e1168));
}
let _e1205 = phi_5187_;
phi_5199_ = _e1205;
if (_e986 > 0f) {
let _e1207 = (*p_5);
let _e1208 = pwPin;
let _e1210 = pwFan;
let _e1212 = ((_e1207 - _e1208) - (_e1210 * _e1063));
let _e1218 = abs(dot((_e1212 * inverseSqrt((dot(_e1212, _e1212) + 0.000001f))), vec2<f32>(-0.62f, 0.78f)));
let _e1219 = pwB;
if _e1219 {
let _e1220 = (*p_5);
let _e1221 = dot(_e1220, vec2<f32>(-0.62f, 0.78f));
param_36 = _e1063;
let _e1226 = pwTurn_f((&param_36));
phi_5185_ = (0.5f + (0.5f * cos((((_e1221 * 12f) + (1.3f * _e1063)) + (5f * _e1226)))));
} else {
phi_5185_ = ((_e1218 * _e1218) * _e1218);
}
let _e1235 = phi_5185_;
let _e1236 = pwM;
param_37 = vec2<f32>((_e1236 * 420f), (3f + _e1063));
let _e1240 = noise_f((&param_37));
let _e1242 = pwM;
let _e1244 = pwA;
param_38 = vec2<f32>((_e1242 * 120f), (_e1244 * 9f));
let _e1247 = noise_f((&param_38));
let _e1250 = pwB;
phi_5199_ = mix(_e1205, ((((_e1205 * select(0.96f, 1f, _e1250)) * (0.42f + (0.95f * _e1235))) * (0.72f + (0.5f * ((_e1240 * 0.6f) + (0.4f * _e1247))))) + (((vec3<f32>(0.198f, 0.1892f, 0.1716f) * _e1235) * _e1235) * _e1235)), vec3(_e986));
}
let _e1266 = phi_5199_;
let _e1270 = pwZ[_e1058];
local_23 = (_e1040 + (_e1080 * _e1270));
local_28 = (_e1050 + (_e1266 * _e1080));
local_31 = (_e1056 - _e1080);
phi_5369_ = _e1042;
phi_5315_ = _e1044;
phi_5303_ = _e1046;
phi_5291_ = _e1048;
phi_5266_ = _e1052;
phi_5265_ = _e1054;
if (_e1080 > _e1054) {
let _e1275 = pwM;
let _e1276 = pwA;
let _e1277 = pwE;
let _e1278 = pwG;
dG = _e1278;
phi_5369_ = _e1065;
phi_5315_ = _e1275;
phi_5303_ = _e1276;
phi_5291_ = _e1277;
phi_5266_ = _e1058;
phi_5265_ = _e1080;
}
let _e1280 = phi_5369_;
let _e1282 = phi_5315_;
let _e1284 = phi_5303_;
let _e1286 = phi_5291_;
let _e1288 = phi_5266_;
let _e1290 = phi_5265_;
local_24 = _e1280;
local_25 = _e1282;
local_26 = _e1284;
local_27 = _e1286;
local_29 = _e1288;
local_30 = _e1290;
continue;
} else {
break;
}
continuing {
let _e1999 = local_23;
phi_5107_ = _e1999;
let _e2002 = local_24;
phi_5034_ = _e2002;
let _e2005 = local_25;
phi_4833_ = _e2005;
let _e2008 = local_26;
phi_4815_ = _e2008;
let _e2011 = local_27;
phi_4794_ = _e2011;
let _e2014 = local_28;
phi_4774_ = _e2014;
let _e2017 = local_29;
phi_4705_ = _e2017;
let _e2020 = local_30;
phi_4701_ = _e2020;
let _e2023 = local_31;
phi_4700_ = _e2023;
phi_4695_ = (_e1058 - 1i);
}
}
let _e1292 = (_e986 < 0f);
if _e1292 {
let _e1294 = local_4;
phi_4702_ = (_e1294 < 0.2f);
} else {
let _e1297 = local_5;
phi_4702_ = (_e1297 > 0.5f);
}
let _e1300 = phi_4702_;
let _e2047 = local_32;
phi_4792_ = _e2047;
let _e2050 = local_33;
phi_4703_ = _e2050;
if _e1300 {
let _e1302 = (*p_5);
dG = select(_e1302, _e504, vec2((_e579 != 0f)));
phi_4792_ = 1f;
phi_4703_ = -1i;
}
let _e1306 = phi_4792_;
let _e1308 = phi_4703_;
let _e1309 = dG;
param_39 = (_e1309 * vec2<f32>(90f, 260f));
let _e1311 = noise_f((&param_39));
let _e1312 = dG;
let _e1314 = f32(_e1308);
param_40 = ((_e1312 * 17f) + vec2((_e1314 * 5f)));
let _e1318 = noise_f((&param_40));
let _e1321 = given.uOwn[5i];
phi_4706_ = vec3<f32>(0.88f, 0.19f, 0.09f);
if (_e1321 > 0f) {
phi_4706_ = mix(vec3<f32>(0.88f, 0.19f, 0.09f), _e870, vec3(_e1321));
}
let _e1326 = phi_4706_;
let _e1327 = (_e1321 < 0f);
phi_4715_ = _e1326;
if _e1327 {
phi_4715_ = mix(_e1326, vec3<f32>(0.8f, 0.77f, 0.71f), vec3(-(_e1321)));
}
let _e1332 = phi_4715_;
let _e1333 = (_e532 > 0f);
phi_4709_ = vec3<f32>(0.855f, 0.78f, 0.635f);
if _e1333 {
param_41 = (_e504 * 5f);
let _e1335 = noise_f((&param_41));
phi_4709_ = mix(vec3<f32>(0.855f, 0.78f, 0.635f), (vec3<f32>(0.04f, 0.041f, 0.048f) * (0.8f + (0.5f * _e1335))), vec3(smoothstep(0f, 1f, _e532)));
}
let _e1343 = phi_4709_;
phi_4710_ = _e1343;
if (_e532 < 0f) {
param_42 = (_e504 * vec2<f32>(160f, 40f));
let _e1346 = noise_f((&param_42));
param_43 = (_e504 * vec2<f32>(40f, 160f));
let _e1350 = noise_f((&param_43));
phi_4710_ = mix(_e1343, (_e834 * ((0.92f + (0.1f * _e1346)) + (0.08f * _e1350))), vec3(-(_e532)));
}
let _e1358 = phi_4710_;
let _e1361 = given.uOwn[2i];
phi_4748_ = _e939;
if (_e1361 > 0f) {
phi_4748_ = mix(_e939, _e925, _e1361);
}
let _e1365 = phi_4748_;
phi_4747_ = _e1365;
if (_e1361 < 0f) {
let _e1367 = q0_[0u];
let _e1369 = q0_[1u];
phi_4747_ = mix(_e939, max(_e939, ((abs(_e1367) + abs(_e1369)) * 0.72f)), -(_e1361));
}
let _e1377 = phi_4747_;
let _e1378 = pwB;
if _e1378 {
phi_4869_ = 0f;
phi_4749_ = mix(_e1358, _e1332, vec3((1f - smoothstep(0.398f, 0.402f, _e1377))));
} else {
phi_4733_ = _e1332;
if _e1292 {
phi_4733_ = mix(_e1332, _e1358, vec3((-0.8f * _e986)));
}
let _e1387 = phi_4733_;
let _e1391 = pwPig[(1i + (_e956 & 3i))];
let _e1402 = ((_e925 - 0.47f) * 17.857141f);
param_44 = vec2<f32>(fract((0.25f - _e932)), (0.06f + (0.88f * clamp(_e1402, 0f, 1f))));
let _e1409 = piece_f((&param_44));
m = _e1409;
let _e1413 = (smoothstep(-0.03f, 0.03f, _e1402) * (1f - smoothstep(0.97f, 1.03f, _e1402)));
let _e1415 = m[0u];
let _e1417 = m[1u];
let _e1419 = m[2u];
let _e1422 = _e1409.xyz;
let _e1429 = m[3u];
let _e1435 = (mix(mix(_e1387, mix(vec3<f32>(0.2f, 0.23f, 0.27f), (_e1391.xyz * 0.9f), vec3<f32>(0.75f, 0.75f, 0.75f)), vec3(smoothstep(0.383f, 0.386f, _e925))), _e1358, vec3(smoothstep(0.44f, 0.442f, _e925))) * mix(vec3<f32>(1f, 1f, 1f), (mix(vec3<f32>(0.55f, 0.55f, 0.55f), (_e1422 / vec3(max(max(_e1415, max(_e1417, _e1419)), 0.01f))), vec3<f32>(0.72f, 0.72f, 0.72f)) * 0.86f), vec3((_e1413 * clamp((_e1429 * 1.3f), 0f, 1f)))));
let _e1439 = (fract(((_e931 * 11.459155f) + 0.5f)) - 0.5f);
let _e1446 = (fract(((_e931 * 1.9098592f) + 0.5f)) - 0.5f);
let _e1453 = abs((_e925 - 0.498f));
param_45 = (_e1453 - 0.028f);
param_46 = 0.0008f;
let _e1455 = pwLine_f((&param_45), (&param_46));
param_47 = ((_e1439 * 0.08726647f) * _e925);
param_48 = 0.0005f;
let _e1456 = pwLine_f((&param_47), (&param_48));
param_49 = ((_e1446 * 0.5235988f) * _e925);
param_50 = 0.0006f;
let _e1462 = pwLine_f((&param_49), (&param_50));
param_51 = (_e925 - 0.531f);
param_52 = 0.0004f;
let _e1466 = pwLine_f((&param_51), (&param_52));
let _e1469 = q0_[1u];
param_53 = _e1469;
param_54 = 0.0005f;
let _e1470 = pwLine_f((&param_53), (&param_54));
param_55 = (abs((length((_e918 + vec2<f32>(0.62f, 0f))) - 0.1325f)) - 0.0275f);
param_56 = 0.0005f;
let _e1478 = pwLine_f((&param_55), (&param_56));
if (_e1308 < 0i) {
phi_4742_ = (0.8f * max(max(max(_e1455, (_e1456 * step(abs((_e925 - 0.5285f)), 0.0028f))), max((_e1462 * step(_e1453, 0.028f)), _e1466)), (0.55f * max((_e1470 * step(abs((_e925 - 0.733f)), 0.217f)), _e1478))));
} else {
phi_4742_ = 0f;
}
let _e1485 = phi_4742_;
phi_4877_ = _e1485;
phi_4746_ = _e1435;
if _e573 {
if _e1333 {
phi_4743_ = ((_e1422 * (_e532 * _e1413)) * 0.4f);
} else {
phi_4743_ = vec3<f32>(0f, 0f, 0f);
}
let _e1492 = phi_4743_;
phi_4877_ = (_e1485 * (1f - _e533));
phi_4746_ = (_e1435 + _e1492);
}
let _e1495 = phi_4877_;
let _e1497 = phi_4746_;
let _e1498 = pwWide;
phi_4750_ = _e1497;
if _e1498 {
phi_4750_ = mix(_e1497, _e1358, vec3(((smoothstep(0f, 0.3f, max(abs(_e507), abs(_e1361))) * smoothstep(0.3f, 0.31f, _e925)) * step(_e925, 0.442f))));
}
let _e1510 = phi_4750_;
phi_4869_ = _e1495;
phi_4749_ = _e1510;
}
let _e1512 = phi_4869_;
let _e1514 = phi_4749_;
let _e1516 = p0_[0u];
let _e1519 = p0_[1u];
let _e1521 = ((_e1516 + 0.8f) + (0.01f * _e1519));
let _e1522 = (1f - _e533);
let _e1542 = local_6;
let _e1545 = local_7;
let _e1546 = (_e1545 + ((_e1514 * ((1f - ((_e1522 * 0.78f) * exp((-(abs(_e1521)) * select(22f, 11f, (_e1521 > 0f)))))) + ((_e1522 * 0.05f) * exp((((0.2f - _e1521) * (_e1521 - 0.2f)) * 81f))))) * _e1542));
let _e1547 = (_e1308 >= 0i);
phi_4868_ = _e1512;
phi_4866_ = _e1546;
if _e1547 {
param_57 = _e1314;
let _e1548 = pwWash_f((&param_57));
let _e1549 = pwB;
phi_4800_ = _e1306;
if _e1549 {
phi_4800_ = (_e1306 + 0.011f);
}
let _e1552 = phi_4800_;
param_58 = (_e1552 - 0.0185f);
param_59 = 0.0008f;
let _e1554 = pwLine_f((&param_58), (&param_59));
param_60 = (_e1552 - 0.0145f);
param_61 = 0.0005f;
let _e1556 = pwLine_f((&param_60), (&param_61));
let _e1557 = max(_e1554, _e1556);
if (_e1308 == 0i) {
phi_4803_ = 180f;
} else {
if (_e1308 == 2i) {
phi_4802_ = 120f;
} else {
phi_4802_ = select(30f, 72f, (_e1308 == 4i));
}
let _e1563 = phi_4802_;
phi_4803_ = _e1563;
}
let _e1565 = phi_4803_;
let _e1567 = local_8;
let _e1574 = local_9;
let _e1576 = pwB;
let _e1577 = !(_e1576);
phi_3304_ = _e1577;
if _e1577 {
phi_3304_ = ((_e1308 & 1i) == 0i);
}
let _e1581 = phi_3304_;
phi_4850_ = _e1557;
if _e1581 {
param_62 = ((((fract((_e1567 * _e1565)) - 0.5f) / _e1565) * 6.2831855f) * _e1574);
param_63 = 0.0006f;
let _e1582 = pwLine_f((&param_62), (&param_63));
phi_4850_ = max(_e1557, (_e1582 * step(abs((_e1552 - 0.0165f)), select(0.0055f, 0.002f, (_e1308 == 6i)))));
}
let _e1591 = phi_4850_;
let _e1592 = (_e1308 == 6i);
phi_4851_ = _e1591;
if _e1592 {
let _e1593 = pwB;
phi_4851_ = (_e1591 * select(0.6f, 1f, _e1593));
}
let _e1597 = phi_4851_;
let _e1598 = (_e1597 * _e1548);
phi_4865_ = _e1598;
if _e1327 {
phi_4865_ = (_e1598 * (1f + _e1321));
}
let _e1602 = phi_4865_;
let _e1603 = pwB;
phi_4879_ = _e1602;
phi_4867_ = _e1546;
if (_e1603 && _e1592) {
let _e1606 = local_10;
let _e1608 = ((0.474f - _e1606) * 33.333336f);
let _e1610 = dG[0u];
let _e1612 = dG[1u];
param_64 = vec2<f32>(fract((atan2(_e1610, (_e1612 + 0.0000137f)) * 0.15915494f)), (0.06f + (0.88f * clamp(_e1608, 0f, 1f))));
let _e1621 = piece_f((&param_64));
m_1 = _e1621;
let _e1627 = m_1[0u];
let _e1629 = m_1[1u];
let _e1631 = m_1[2u];
let _e1641 = m_1[3u];
let _e1649 = local_11;
param_65 = (abs((_e1649 - 0.459f)) - 0.015f);
param_66 = 0.0006f;
let _e1653 = pwLine_f((&param_65), (&param_66));
phi_4879_ = max(_e1602, (_e1653 * 0.7f));
phi_4867_ = (_e1546 * mix(vec3<f32>(1f, 1f, 1f), (mix(vec3<f32>(0.6f, 0.6f, 0.6f), (_e1621.xyz / vec3(max(max(_e1627, max(_e1629, _e1631)), 0.01f))), vec3<f32>(0.55f, 0.55f, 0.55f)) * 0.9f), vec3(((smoothstep(-0.05f, 0.05f, _e1608) * (1f - smoothstep(0.95f, 1.05f, _e1608))) * clamp((_e1641 * 1.2f), 0f, 1f)))));
}
let _e1657 = phi_4879_;
let _e1659 = phi_4867_;
phi_4868_ = _e1657;
phi_4866_ = _e1659;
}
let _e1661 = phi_4868_;
let _e1663 = phi_4866_;
let _e1669 = dG[1u];
let _e1681 = pwB;
if _e1681 {
phi_4880_ = (_e939 < 0.82f);
} else {
phi_4880_ = (_e925 < 0.62f);
}
let _e1685 = phi_4880_;
let _e1686 = pwWide;
phi_4949_ = _e1685;
if _e1686 {
phi_4949_ = (_e1033 > 0f);
}
let _e1689 = phi_4949_;
phi_4940_ = _e1031;
if (_e986 < -0.5f) {
phi_4940_ = min(_e1031, (max(_e1308, 0i) + 1i));
}
let _e1695 = phi_4940_;
phi_4945_ = _e1695;
if _e508 {
phi_4945_ = min(_e1695, (max(_e1308, 0i) + 3i));
}
let _e1700 = phi_4945_;
phi_5051_ = 0f;
phi_4950_ = 1f;
phi_4943_ = max(_e1308, 0i);
loop {
let _e1703 = phi_5051_;
let _e1705 = phi_4950_;
let _e1707 = phi_4943_;
local_14 = _e1705;
local_36 = _e1705;
local_16 = _e1703;
local_37 = _e1703;
if (((_e1707 < 7i) && (_e1707 <= _e1700)) && _e1689) {
let _e1713 = pwZ[_e1707];
let _e1715 = local_12;
let _e1724 = (max((_e1713 - _e1715), 0f) * select(1f, 0.2f, (((_e1308 < 0i) && (_e939 < 0.4f)) && (_e925 < 0.45f))));
let _e1726 = given.uTone;
let _e1728 = (_e1724 * mix(0.55f, 0.3f, _e1726));
let _e1730 = (*p_5);
let _e1731 = (_e1707 == _e1308);
param_67 = _e1707;
param_68 = (_e1730 + (vec2<f32>(-0.62f, 0.78f) * select(_e1724, 0.002f, _e1731)));
let _e1735 = pwD_f((&param_67), (&param_68));
if _e1731 {
let _e1737 = local_13;
phi_5394_ = ((_e1735 - _e1737) * 499.99997f);
phi_5353_ = _e1705;
} else {
phi_5394_ = _e1703;
phi_5353_ = (_e1705 * (1f - (mix(0.52f, 0.36f, clamp((_e1724 * 10f), 0f, 1f)) * (1f - smoothstep((-0.0022f - _e1728), (0.0022f + _e1728), _e1735)))));
}
let _e1750 = phi_5394_;
let _e1752 = phi_5353_;
local_34 = _e1750;
local_35 = _e1752;
continue;
} else {
break;
}
continuing {
let _e2088 = local_34;
phi_5051_ = _e2088;
let _e2091 = local_35;
phi_4950_ = _e2091;
phi_4943_ = (_e1707 + 1i);
}
}
let _e1754 = (_e793 < 0f);
let _e2100 = local_36;
phi_4957_ = _e2100;
if _e1754 {
let _e1757 = local_14;
phi_4957_ = mix(_e1757, 1f, -(_e793));
}
let _e1760 = phi_4957_;
let _e1761 = (_e1308 < 0i);
phi_5004_ = _e1760;
if _e1761 {
phi_5004_ = mix(1f, _e1760, smoothstep(0f, 0.12f, _e746));
}
let _e1765 = phi_5004_;
phi_5007_ = _e1765;
if _e1292 {
phi_5007_ = mix(_e1765, 1f, (-0.45f * _e986));
}
let _e1769 = phi_5007_;
let _e1774 = (mix((_e1663 * (((0.955f + (0.06f * _e1311)) + (0.05f * _e1318)) + (0.01f * sin((_e1669 * 820f))))), vec3<f32>(0.23f, 0.17f, 0.13f), vec3(((0.8f * _e1661) * (0.55f + (0.6f * _e1318))))) * mix(select(vec3<f32>(0.26f, 0.23f, 0.26f), vec3<f32>(0.36f, 0.28f, 0.28f), vec3(_e1761)), vec3<f32>(1f, 1f, 1f), vec3(_e1769)));
phi_5086_ = _e1774;
let _e2108 = local_37;
phi_5084_ = _e2108;
if (_e1754 && _e1547) {
let _e1782 = local_15;
param_69 = (_e1782 + 0.0012f);
param_70 = 0.0013f;
let _e1784 = pwLine_f((&param_69), (&param_70));
let _e1789 = local_16;
phi_5086_ = mix(_e1774, select(vec3<f32>(0.23f, 0.17f, 0.13f), vec3<f32>(0.092f, 0.068f, 0.052f), vec3((_e532 > 0.5f))), vec3(((_e793 * -0.9f) * _e1784)));
phi_5084_ = mix(_e1789, 0f, -(_e793));
}
let _e1792 = phi_5086_;
let _e1794 = phi_5084_;
if _e1761 {
phi_5082_ = 0f;
} else {
let _e1796 = local_17;
phi_5082_ = smoothstep(-0.0045f, -0.0005f, _e1796);
}
let _e1799 = phi_5082_;
let _e1809 = pwB;
let _e1813 = ((select(_e925, _e939, _e1809) - 0.06f) - (0.5f * _e555));
let _e1818 = (_e553 * exp(((-(_e1813) * _e1813) * 260f)));
let _e1828 = pwZ[6i];
let _e1831 = given.uLoop;
let _e1833 = (1.5707964f - (6.2831855f * _e1831));
let _e1835 = local_18;
let _e1836 = ((_e1828 + 0.006f) - _e1835);
let _e1837 = pwPin;
let _e1838 = pwFan;
let _e1839 = pwB;
let _e1842 = (_e1837 + (_e1838 * select(6f, 1f, _e1839)));
let _e1845 = vec2<f32>(cos(_e1833), sin(_e1833));
dir = _e1845;
let _e1847 = dir[1u];
let _e1850 = dir[0u];
let _e1852 = (*p_5);
phi_5123_ = ((_e1852 + (vec2<f32>(-0.62f, 0.78f) * _e1836)) - _e1842);
phi_5122_ = ((((_e1792 * (1f + ((_e1799 * clamp(_e1794, -1f, 1f)) * 0.18f))) + (((vec3<f32>(1f, 0.72f, 0.3f) * _e1799) * _e548) * 0.3f)) * (1f + (_e1818 * 0.16f))) + ((mix(vec3<f32>(1f, 0.8f, 0.45f), _e870, vec3<f32>(0.5f, 0.5f, 0.5f)) * _e1818) * (0.05f + (0.35f * _e1799))));
phi_5121_ = 0i;
loop {
let _e1857 = phi_5123_;
let _e1859 = phi_5122_;
let _e1861 = phi_5121_;
local_19 = _e1859;
if (_e1861 < 2i) {
let _e1863 = dot(_e1857, _e1845);
let _e1864 = (_e1861 == 0i);
if _e1864 {
phi_5124_ = (0.002f + (_e1836 * 0.35f));
} else {
let _e1867 = pwPx;
phi_5124_ = _e1867;
}
let _e1869 = phi_5124_;
let _e1870 = (_e1863 > 0.25f);
let _e1871 = select(0.0145f, 0.0095f, _e1870);
let _e1872 = -(_e1869);
let _e1881 = (1f - smoothstep(_e1872, _e1869, max((abs(dot(_e1857, vec2<f32>(-(_e1847), _e1850))) - 0.0011f), max(-(_e1863), (_e1863 - 0.498f)))));
let _e1886 = ((_e1857 - (_e1845 * select(0f, 0.498f, _e1870))) / vec2(_e1871));
let _e1891 = (1f - smoothstep(_e1872, _e1869, ((length(_e1886) - 1f) * _e1871)));
let _e1907 = given.uLevel;
if _e1864 {
if _e1761 {
phi_5137_ = smoothstep(0f, 0.14f, _e746);
} else {
phi_5137_ = 1f;
}
let _e1913 = phi_5137_;
phi_5397_ = (_e1859 * (vec3<f32>(1f, 1f, 1f) - (vec3<f32>(0.8f, 0.83f, 0.8f) * (_e1913 * max((_e1881 * 0.5f), (_e1891 * 0.55f))))));
} else {
phi_5397_ = mix(mix(_e1859, (vec3<f32>(0.16f, 0.18f, 0.26f) * (0.85f + (0.3f * sin((_e1863 * 900f))))), vec3(_e1881)), (mix(vec3<f32>(0.3f, 0.19f, 0.07f), vec3<f32>(0.86f, 0.66f, 0.32f), vec3(clamp((0.5f + (0.55f * dot(_e1886, vec2<f32>(-0.62f, 0.78f)))), 0f, 1f))) + (((vec3<f32>(1f, 0.9f, 0.66f) * (0.55f + (0.5f * _e548))) * (1f - smoothstep(0.1f, 0.42f, length((_e1886 - vec2<f32>(-0.279f, 0.351f)))))) + (vec3<f32>(0.16f, 0.12f, 0.05f) * _e1907))), vec3(_e1891));
}
let _e1931 = phi_5397_;
let _e1932 = (*p_5);
local_38 = (_e1932 - _e1842);
local_39 = _e1931;
continue;
} else {
break;
}
continuing {
let _e2114 = local_38;
phi_5123_ = _e2114;
let _e2117 = local_39;
phi_5122_ = _e2117;
phi_5121_ = (_e1861 + 1i);
}
}
let _e1941 = local_19;
let _e1944 = given.uLevel;
let _e1948 = pwPin;
let _e1950 = pwPin;
let _e1952 = dot((_e504 - _e1948), (_e504 - _e1950));
return ((_e1941 * mix(vec3<f32>(1.05f, 1.03f, 0.98f), vec3<f32>(0.8f, 0.79f, 0.82f), vec3(smoothstep(0.15f, 1.6f, length((_e504 - vec2<f32>(-0.55f, 0.55f))))))) * (vec3((1f + (0.05f * _e1944))) + (vec3<f32>(1f, 0.8f, 0.5f) * ((0.18f * _e548) * exp((_e1952 * -18f))))));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e443 = (*a);
let _e444 = cos(_e443);
let _e445 = (*a);
let _e446 = sin(_e445);
return mat2x2<f32>(vec2<f32>(_e444, -(_e446)), vec2<f32>(_e446, _e444));
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_71: f32;
var phi_5406_: f32;
let _e446 = given.uStand[0u];
param_71 = _e446;
let _e447 = rot_f((&param_71));
let _e448 = (*p_6);
(*p_6) = (_e447 * _e448);
let _e452 = given.uBend[0u];
if (_e452 > 1.5f) {
let _e454 = (6.2831855f / _e452);
let _e455 = (*p_6);
let _e456 = length(_e455);
if (_e456 > 0.00001f) {
let _e459 = (*p_6)[1u];
let _e461 = (*p_6)[0u];
phi_5406_ = atan2(_e459, _e461);
} else {
phi_5406_ = 0f;
}
let _e464 = phi_5406_;
let _e471 = abs(((_e464 - (floor((_e464 / _e454)) * _e454)) - (3.1415927f / _e452)));
(*p_6) = (vec2<f32>(cos(_e471), sin(_e471)) * _e456);
}
let _e478 = given.uBend[1u];
let _e480 = (*p_6);
let _e481 = (*p_6);
let _e486 = (*p_6);
(*p_6) = (_e486 * max(0.2f, (1f + ((0.55f * _e478) * dot(_e480, _e481)))));
let _e490 = given.uBend[2u];
let _e493 = (*p_6)[1u];
let _e496 = given.uTime;
let _e500 = (*p_6)[1u];
let _e508 = (*p_6)[0u];
let _e513 = (*p_6)[0u];
let _e522 = (*p_6);
(*p_6) = (_e522 + (vec2<f32>((sin(((_e493 * 9f) + (_e496 * 0.53f))) + (0.6f * sin(((_e500 * 21f) - (_e496 * 0.71f))))), (sin(((_e508 * 8f) - (_e496 * 0.47f))) + (0.6f * sin(((_e513 * 19f) + (_e496 * 0.67f)))))) * (0.02f * _e490)));
let _e524 = (*p_6);
let _e527 = given.uStand[3u];
let _e531 = given.uStand;
return ((_e524 / vec2(_e527)) + _e531.yz);
}
fn main_1() {
var param_72: vec2<f32>;
var param_73: vec2<f32>;
var param_74: vec3<f32>;
var param_75: vec2<f32>;
var param_76: vec3<f32>;
var param_77: f32;
var param_78: vec3<f32>;
var param_79: vec2<f32>;
var phi_4527_: vec2<f32>;
var phi_4528_: vec3<f32>;
let _e451 = gl_FragCoord_1[0u];
let _e454 = given.uRes[1u];
let _e456 = gl_FragCoord_1[1u];
let _e458 = gl_FragCoord_1;
let _e463 = vec4<f32>(_e451, (_e454 - _e456), _e458.z, _e458.w).xy;
let _e465 = given.uRes;
let _e469 = ((_e463 - (_e465 * 0.5f)) / vec2(_e454));
let _e471 = given.uSize;
let _e474 = (_e469 / vec2((0.5f + _e471)));
let _e476 = given.uWorld;
let _e477 = (_e476 > 0.5f);
phi_4527_ = _e474;
if _e477 {
param_72 = _e474;
let _e478 = worldStand_f((&param_72));
phi_4527_ = _e478;
}
let _e480 = phi_4527_;
param_73 = _e480;
let _e481 = render_f((&param_73));
let _e482 = max(_e481, vec3<f32>(0f, 0f, 0f));
phi_4528_ = _e482;
if _e477 {
param_74 = _e482;
param_75 = _e469;
let _e483 = worldColour_f((&param_74), (&param_75));
phi_4528_ = _e483;
}
let _e485 = phi_4528_;
param_76 = _e485;
let _e487 = given.uHue;
param_77 = _e487;
let _e488 = hueShift_f((&param_76), (&param_77));
param_78 = _e488;
let _e489 = grade_f((&param_78));
let _e491 = given.uTime;
param_79 = (_e463 + vec2((fract(_e491) * 91.7f)));
let _e496 = hash21_f((&param_79));
let _e501 = clamp((_e489 + vec3(((_e496 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e501.x, _e501.y, _e501.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
