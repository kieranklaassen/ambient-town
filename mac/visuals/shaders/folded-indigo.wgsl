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
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> fiInk: vec3<f32>;
var<private> fiOther: f32;
var<private> fiSack: f32;
var<private> fiPx: f32;
var<private> fiPaper: f32;
var<private> fiTone: f32;
var<private> fiThread: f32;
var<private> fiLit: f32;
var<private> fiLamp: vec2<f32>;
var<private> fiBleed: f32;
var<private> fiGain: f32;
var<private> fiCrisp: f32;
var<private> fiSoft: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e327 = (*p);
(*p) = fract((_e327 * vec2<f32>(105.354f, 406.228f)));
let _e330 = (*p);
let _e331 = (*p);
let _e334 = (*p);
(*p) = (_e334 + vec2(dot(_e330, (_e331 + vec2<f32>(47.04f, 47.04f)))));
let _e338 = (*p)[0u];
let _e340 = (*p)[1u];
return fract((_e338 * _e340));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e327 = (*c);
let _e335 = (*c)[2u];
let _e339 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e327.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e339)) * _e335);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e329 = (*c_1);
let _e334 = (*c_1);
let _e340 = (*c_1)[2u];
let _e342 = (*c_1)[1u];
let _e345 = mix(vec4<f32>(_e329.z, _e329.y, -1f, 0.6666667f), vec4<f32>(_e334.y, _e334.z, 0f, -0.33333334f), vec4(step(_e340, _e342)));
q = _e345;
let _e348 = (*c_1)[0u];
let _e353 = (*c_1)[0u];
let _e358 = q[0u];
let _e359 = (*c_1)[0u];
r = mix(vec4<f32>(_e345.x, _e345.y, _e345.w, _e348), vec4<f32>(_e353, _e345.y, _e345.z, _e345.x), vec4(step(_e358, _e359)));
let _e364 = r[0u];
let _e366 = r[3u];
let _e368 = r[1u];
let _e370 = (_e364 - min(_e366, _e368));
let _e372 = r[2u];
let _e373 = r[3u];
let _e374 = r[1u];
let _e381 = r[0u];
let _e384 = r[0u];
return vec3<f32>(abs((_e372 + ((_e373 - _e374) / ((6f * _e370) + 0.000001f)))), (_e370 / (_e381 + 0.000001f)), _e384);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4113_: bool;
let _e331 = given.uCalm;
let _e332 = (_e331 <= 0f);
phi_4113_ = _e332;
if _e332 {
let _e334 = given.uPull;
phi_4113_ = (_e334 <= 0f);
}
let _e337 = phi_4113_;
if _e337 {
let _e338 = (*c_2);
return _e338;
}
let _e339 = (*c_2);
param = _e339;
let _e340 = gradeToHsv_f((&param));
h = _e340;
let _e342 = given.uArcMid;
let _e344 = given.uArcWide;
let _e346 = h[0u];
let _e354 = h[1u];
let _e357 = h[2u];
param_1 = vec3<f32>(fract((_e342 + (_e344 * sin((6.2831855f * (_e346 - 0.32f)))))), (_e354 * 0.9f), _e357);
let _e359 = gradeToRgb_f((&param_1));
let _e360 = (*c_2);
let _e362 = given.uPull;
(*c_2) = mix(_e360, _e359, vec3(_e362));
let _e365 = (*c_2);
let _e367 = (*c_2);
(*c_2) = mix(_e367, vec3(dot(_e365, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e331));
let _e371 = min(_e331, 0.5f);
let _e372 = (*c_2);
return ((_e372 * (1f - (0.2f * _e371))) + vec3((0.024f * _e371)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e328 = (*turn);
let _e329 = (_e328 * 6.2831855f);
let _e330 = cos(_e329);
let _e331 = (*c_3);
let _e333 = (*c_3);
let _e338 = (*c_3);
return (((_e331 * _e330) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e333) * sin(_e329))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e338)) * (1f - _e330)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e327 = (*c_4);
return dot(_e327, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4412_: f32;
var phi_4413_: vec3<f32>;
var phi_4414_: f32;
let _e331 = (*c_5);
let _e335 = given.uTouch[0u];
(*c_5) = (min(_e331, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e335)));
let _e339 = (*c_5);
let _e342 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e339, vec3((1f + (select(1.1f, 0.7f, (_e342 < 0f)) * _e342)))), vec3<f32>(0f, 0f, 0f));
let _e350 = (*c_5);
param_2 = _e350;
let _e351 = worldLight_f((&param_2));
let _e354 = given.uTouch[3u];
phi_4412_ = _e351;
if (_e354 > 0f) {
let _e356 = (*c_5);
(*c_5) = max((_e356 + vec3((_e354 * (1f - (2f * min(_e351, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e364 = (*c_5);
param_3 = _e364;
let _e365 = worldLight_f((&param_3));
phi_4412_ = _e365;
}
let _e367 = phi_4412_;
let _e369 = given.uToned;
if (_e369 > 0f) {
let _e371 = clamp(_e367, 0f, 1f);
if (_e371 < 0.5f) {
let _e375 = given.uTones[0i];
let _e378 = given.uTones[1i];
phi_4413_ = mix(_e375, _e378, vec3(smoothstep(0f, 0.5f, _e371)));
} else {
let _e384 = given.uTones[1i];
let _e387 = given.uTones[2i];
phi_4413_ = mix(_e384, _e387, vec3(smoothstep(0.5f, 1f, _e371)));
}
let _e392 = phi_4413_;
let _e393 = (*c_5);
(*c_5) = mix(_e393, _e392, vec3(_e369));
}
let _e396 = (*c_5);
param_4 = _e396;
let _e397 = worldLight_f((&param_4));
let _e399 = (*c_5);
let _e402 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e397), _e399, vec3((1f + (select(1.2f, 1f, (_e402 < 0f)) * _e402)))), vec3<f32>(0f, 0f, 0f));
let _e412 = given.uMist[3u];
if (_e412 > 0f) {
let _e415 = (*p_1)[1u];
let _e417 = clamp((0.5f + _e415), 0f, 1f);
let _e419 = given.uMistFrom;
if (_e419 < 0f) {
phi_4414_ = mix(1f, (1f - _e417), -(_e419));
} else {
phi_4414_ = mix(1f, _e417, _e419);
}
let _e426 = phi_4414_;
let _e427 = (*c_5);
let _e429 = given.uMist;
(*c_5) = mix(_e427, _e429.xyz, vec3(clamp((_e412 * mix(1f, (1.4f * _e426), abs(_e419))), 0f, 1f)));
}
let _e438 = (*c_5);
let _e440 = given.uEdge;
let _e441 = (*p_1);
return (_e438 * (1f - (_e440 * smoothstep(0.3f, 1.05f, length((_e441 * vec2<f32>(0.8f, 1.1f)))))));
}
fn fiS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e329 = (*x);
let _e330 = (*a);
let _e332 = (*b);
let _e333 = (*a);
(*x) = clamp(((_e329 - _e330) / (_e332 - _e333)), 0f, 1f);
let _e337 = (*x);
let _e338 = (*x);
let _e340 = (*x);
return ((_e337 * _e338) * (3f - (2f * _e340)));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e327 = (*a_1);
let _e328 = cos(_e327);
let _e329 = (*a_1);
let _e330 = sin(_e329);
return mat2x2<f32>(vec2<f32>(_e328, -(_e330)), vec2<f32>(_e330, _e328));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e332 = (*p_2);
let _e333 = floor(_e332);
let _e334 = (*p_2);
let _e335 = fract(_e334);
f = ((_e335 * _e335) * (vec2<f32>(3f, 3f) - (_e335 * 2f)));
param_5 = _e333;
let _e340 = hash21_f((&param_5));
param_6 = (_e333 + vec2<f32>(1f, 0f));
let _e342 = hash21_f((&param_6));
let _e344 = f[0u];
param_7 = (_e333 + vec2<f32>(0f, 1f));
let _e347 = hash21_f((&param_7));
param_8 = (_e333 + vec2<f32>(1f, 1f));
let _e349 = hash21_f((&param_8));
let _e350 = f[0u];
let _e353 = f[1u];
return mix(mix(_e340, _e342, _e344), mix(_e347, _e349, _e350), _e353);
}
fn fiCloth_f(p_3: ptr<function, vec2<f32>>, weave: ptr<function, vec2<f32>>, taken: ptr<function, vec3<f32>>, lit: ptr<function, f32>) -> vec3<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: vec2<f32>;
var param_17: vec2<f32>;
var param_18: f32;
var f_1: vec2<f32>;
var g: vec2<f32>;
var w: vec2<f32>;
var param_19: f32;
var param_20: f32;
var param_21: f32;
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var h_1: vec2<f32>;
var param_31: f32;
var param_32: f32;
var param_33: f32;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var phi_4289_: vec3<f32>;
let _e368 = fiTone;
if (_e368 != 0f) {
let _e370 = (*taken);
let _e371 = fiTone;
let _e375 = fiInk;
let _e376 = fiThread;
let _e378 = fiTone;
(*taken) = max(((_e370 * (1f + (1.2f * _e371))) + (_e375 * ((0.1f * _e376) + (0.35f * _e378)))), vec3<f32>(0f, 0f, 0f));
}
let _e384 = fiLit;
let _e385 = (*lit);
(*lit) = (_e385 + _e384);
let _e387 = fiPaper;
if (_e387 > 0f) {
let _e389 = (*p_3);
let _e391 = ((_e389 * 3.1f) + vec2<f32>(5f, 5f));
let _e392 = fiLamp;
let _e394 = (_e391 + (_e392 * 0.09f));
param_9 = _e391;
let _e395 = noise_f((&param_9));
param_10 = ((_e391 * 2.3f) + vec2<f32>(9f, 9f));
let _e400 = noise_f((&param_10));
param_11 = (_e391 * 5.1f);
let _e406 = noise_f((&param_11));
param_12 = _e394;
let _e411 = noise_f((&param_12));
param_13 = ((_e394 * 2.3f) + vec2<f32>(9f, 9f));
let _e416 = noise_f((&param_13));
param_14 = (_e394 * 5.1f);
let _e422 = noise_f((&param_14));
let _e427 = fiPaper;
let _e431 = (*p_3)[0u];
let _e433 = (*p_3);
param_15 = (_e433 * 5f);
let _e435 = noise_f((&param_15));
let _e439 = (*p_3)[1u];
param_16 = vec2<f32>(((_e431 * 190f) + (30f * _e435)), (_e439 * 14f));
let _e442 = noise_f((&param_16));
let _e447 = (*lit);
(*lit) = (_e447 + (_e427 * ((2.2f * (((abs((_e395 - 0.5f)) + (0.5f * abs((_e400 - 0.5f)))) + (0.25f * abs((_e406 - 0.5f)))) - ((abs((_e411 - 0.5f)) + (0.5f * abs((_e416 - 0.5f)))) + (0.25f * abs((_e422 - 0.5f)))))) + (0.05f * (_e442 - 0.5f)))));
let _e449 = fiPaper;
param_17 = _e391;
let _e451 = noise_f((&param_17));
let _e458 = (*taken);
(*taken) = (_e458 * (1f + ((_e449 * 0.5f) * (1f - smoothstep(0f, 0.05f, abs((_e451 - 0.5f)))))));
}
let _e460 = fiSack;
if (_e460 > 0f) {
let _e462 = fiSack;
let _e464 = (*weave)[0u];
let _e467 = (*weave)[1u];
let _e471 = (*lit);
(*lit) = (_e471 + (_e462 * ((0.2f * _e464) + (0.06f * _e467))));
let _e473 = fiSack;
let _e475 = fiSack;
let _e477 = (*weave)[0u];
let _e483 = (*taken);
(*taken) = (_e483 + ((vec3<f32>(0.12f, 0.17f, 0.27f) * _e473) + vec3(((_e475 * 0.5f) * (1f - smoothstep(-0.6f, -0.2f, _e477))))));
}
let _e487 = given.uOwn[5i];
if (_e487 < 0f) {
let _e489 = (*taken);
let _e490 = fiInk;
let _e493 = (*taken);
let _e498 = (*taken);
(*taken) = mix(_e489, ((((_e490 * 1.25f) + vec3<f32>(0.5f, 0.5f, 0.5f)) * exp((-1.9f * dot(_e493, vec3<f32>(0.3333f, 0.3333f, 0.3333f))))) + (_e498 * 0.2f)), vec3(-(_e487)));
}
let _e505 = (*weave)[1u];
let _e509 = (*taken);
let _e511 = (*weave)[1u];
let _e515 = (*weave)[0u];
let _e520 = ((vec3<f32>(0.925f, 0.912f, 0.88f) * (1f + (0.02f * _e505))) * exp((-(_e509) * ((1f + (0.3f * _e511)) + (0.1f * _e515)))));
let _e521 = (*p_3);
let _e525 = (*lit);
let _e527 = (*weave)[0u];
let _e529 = (((0.99f - (0.1f * dot(_e521, vec2<f32>(0.6f, -0.75f)))) + _e525) + (0.07f * _e527));
let _e532 = given.uOwn[7i];
phi_4289_ = _e520;
if (_e532 > 0f) {
param_18 = 0.12f;
let _e534 = rot_f((&param_18));
let _e535 = (*p_3);
let _e539 = (fract(((_e534 * _e535) * vec2<f32>(16.129032f, 16.129032f))) - vec2<f32>(0.5f, 0.5f));
f_1 = _e539;
g = abs(_e539);
let _e541 = fiPx;
w = vec2<f32>((0.055f + (_e541 * 8f)), 0.05f);
let _e545 = fiPx;
let _e546 = (_e545 * 16.129032f);
let _e547 = (_e546 + 0.02f);
let _e549 = w[0u];
let _e551 = w[0u];
param_19 = _e551;
param_20 = (_e549 - _e547);
let _e553 = g[1u];
param_21 = _e553;
let _e554 = fiS_f((&param_19), (&param_20), (&param_21));
let _e555 = (0.32f - _e546);
param_22 = 0.34f;
param_23 = _e555;
let _e557 = g[0u];
param_24 = _e557;
let _e558 = fiS_f((&param_22), (&param_23), (&param_24));
let _e560 = w[0u];
let _e562 = w[0u];
param_25 = _e562;
param_26 = (_e560 - _e547);
let _e563 = g[0u];
param_27 = _e563;
let _e564 = fiS_f((&param_25), (&param_26), (&param_27));
param_28 = 0.34f;
param_29 = _e555;
let _e565 = g[1u];
param_30 = _e565;
let _e566 = fiS_f((&param_28), (&param_29), (&param_30));
let _e569 = fiLamp;
h_1 = abs((_e539 + (_e569 * 0.07f)));
let _e573 = w[0u];
let _e575 = w[0u];
param_31 = (_e573 + 0.03f);
param_32 = (_e575 - 0.03f);
let _e578 = h_1[1u];
param_33 = _e578;
let _e579 = fiS_f((&param_31), (&param_32), (&param_33));
param_34 = 0.36f;
param_35 = 0.3f;
let _e581 = h_1[0u];
param_36 = _e581;
let _e582 = fiS_f((&param_34), (&param_35), (&param_36));
let _e584 = w[0u];
let _e586 = w[0u];
param_37 = (_e584 + 0.03f);
param_38 = (_e586 - 0.03f);
let _e588 = h_1[0u];
param_39 = _e588;
let _e589 = fiS_f((&param_37), (&param_38), (&param_39));
param_40 = 0.36f;
param_41 = 0.3f;
let _e590 = h_1[1u];
param_42 = _e590;
let _e591 = fiS_f((&param_40), (&param_41), (&param_42));
let _e596 = given.uKind[4i];
let _e598 = given.uHits;
let _e604 = f_1[0u];
let _e605 = h_1[1u];
let _e608 = f_1[1u];
let _e609 = h_1[0u];
phi_4289_ = mix((_e520 * (1f - ((0.45f * _e532) * max((_e579 * _e582), (_e589 * _e591))))), (mix(vec3<f32>(0.95f, 0.93f, 0.88f), _e596, vec3((0.25f + (0.6f * _e598)))) * (0.86f + (0.14f * cos((max((_e604 * _e605), (_e608 * _e609)) * 160f))))), vec3((max((_e554 * _e558), (_e564 * _e566)) * _e532)));
}
let _e625 = phi_4289_;
return ((_e625 * mix(vec3<f32>(0.78f, 0.84f, 0.95f), vec3<f32>(1f, 1f, 1f), vec3(clamp(_e529, 0f, 1f)))) * _e529);
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e327 = (*x_1);
let _e329 = (clamp(_e327, 0f, 1f) * 15f);
let _e331 = i32(floor(_e329));
let _e334 = given.uBands[_e331];
let _e339 = given.uBands[min((_e331 + 1i), 15i)];
return mix(_e334, _e339, fract(_e329));
}
fn fiPleats_f(d: ptr<function, vec2<f32>>, n: ptr<function, f32>, seed: ptr<function, f32>) -> vec2<f32> {
var param_43: vec2<f32>;
var param_44: vec2<f32>;
var param_45: vec2<f32>;
var param_46: vec2<f32>;
let _e333 = (*d);
let _e334 = (*n);
let _e337 = (*d)[1u];
let _e340 = (*d)[0u];
let _e343 = (_e333 + (vec2<f32>(-(_e337), _e340) * (0.22f / _e334)));
let _e344 = (*d);
let _e345 = (*n);
let _e347 = (*seed);
param_43 = ((_e344 * _e345) + vec2(_e347));
let _e350 = noise_f((&param_43));
let _e351 = (*n);
let _e353 = (*seed);
param_44 = ((_e343 * _e351) + vec2(_e353));
let _e356 = noise_f((&param_44));
let _e357 = (*d);
let _e358 = (*n);
let _e361 = (*seed);
param_45 = ((((_e357 * _e358) * 2.7f) + vec2(_e361)) + vec2<f32>(9f, 9f));
let _e365 = noise_f((&param_45));
let _e366 = (*n);
let _e369 = (*seed);
param_46 = ((((_e343 * _e366) * 2.7f) + vec2(_e369)) + vec2<f32>(9f, 9f));
let _e373 = noise_f((&param_46));
return vec2<f32>(((_e350 * 0.65f) + (_e365 * 0.35f)), ((_e356 * 0.65f) + (_e373 * 0.35f)));
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_47: vec2<f32>;
var param_48: vec2<f32>;
let _e329 = (*p_4);
param_47 = _e329;
let _e330 = hash21_f((&param_47));
let _e331 = (*p_4);
param_48 = ((_e331 + vec2(_e330)) + vec2<f32>(17.3f, 17.3f));
let _e335 = hash21_f((&param_48));
return vec2<f32>(_e330, _e335);
}
fn fbm_f(p_5: ptr<function, vec2<f32>>) -> f32 {
var param_49: vec2<f32>;
var param_50: f32;
var phi_4288_: f32;
var phi_4287_: f32;
var phi_4286_: i32;
var local: f32;
var local_1: f32;
var local_2: f32;
phi_4288_ = 0.5f;
phi_4287_ = 0f;
phi_4286_ = 0i;
loop {
let _e330 = phi_4288_;
let _e332 = phi_4287_;
let _e334 = phi_4286_;
local = _e332;
if (_e334 < 5i) {
let _e336 = (*p_5);
param_49 = _e336;
let _e337 = noise_f((&param_49));
param_50 = 0.5f;
let _e340 = rot_f((&param_50));
let _e341 = (*p_5);
(*p_5) = (((_e340 * _e341) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_1 = (_e330 * 0.5f);
local_2 = (_e332 + (_e330 * _e337));
continue;
} else {
break;
}
continuing {
let _e351 = local_1;
phi_4288_ = _e351;
let _e354 = local_2;
phi_4287_ = _e354;
phi_4286_ = (_e334 + 1i);
}
}
let _e348 = local;
return _e348;
}
fn fiSoak_f(d_1: ptr<function, f32>, r_1: ptr<function, f32>, soft: ptr<function, f32>) -> f32 {
var param_51: f32;
var param_52: f32;
var param_53: f32;
let _e332 = (*r_1);
let _e333 = (*d_1);
let _e334 = (_e332 - _e333);
let _e335 = (*soft);
param_51 = -(_e335);
let _e337 = (*soft);
param_52 = _e337;
param_53 = _e334;
let _e338 = fiS_f((&param_51), (&param_52), (&param_53));
let _e339 = (*r_1);
let _e346 = (*soft);
let _e348 = (*soft);
let _e350 = ((_e334 - _e346) / (_e348 * 0.8f));
return ((_e338 * (0.3f + (0.7f * clamp((_e334 / (_e339 + 0.02f)), 0f, 1f)))) + (0.16f * exp((-(_e350) * _e350))));
}
fn fiTint_f(k: ptr<function, i32>) -> vec3<f32> {
let _e327 = fiInk;
let _e328 = (*k);
let _e331 = given.uKind[_e328];
let _e335 = fiOther;
let _e339 = fiOther;
return mix(_e327, ((((vec3<f32>(1f, 1f, 1f) - _e331) * 2f) + vec3<f32>(0.3f, 0.3f, 0.3f)) - vec3((0.25f * _e335))), vec3((0.2f + (0.8f * _e339))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_344_: bool;
var phi_351_: bool;
var phi_358_: bool;
let _e328 = (*uv)[0u];
let _e329 = (_e328 < 0f);
phi_344_ = _e329;
if !(_e329) {
let _e331 = (*uv)[0u];
phi_344_ = (_e331 > 1f);
}
let _e334 = phi_344_;
phi_351_ = _e334;
if !(_e334) {
let _e337 = (*uv)[1u];
phi_351_ = (_e337 < 0f);
}
let _e340 = phi_351_;
phi_358_ = _e340;
if !(_e340) {
let _e343 = (*uv)[1u];
phi_358_ = (_e343 > 1f);
}
let _e346 = phi_358_;
if _e346 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e347 = (*uv);
let _e348 = textureSample(uMapT, uMapS, _e347);
return _e348;
}
fn fiRoot_f(x_2: ptr<function, f32>) -> f32 {
let _e327 = (*x_2);
return sqrt(max(_e327, 0f));
}
fn fiWeave_f(q_1: ptr<function, vec2<f32>>) -> vec2<f32> {
var c_6: vec2<f32>;
var r_2: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: f32;
var param_57: f32;
var param_58: f32;
let _e334 = fiSack;
let _e336 = (130f - (88f * _e334));
let _e337 = (*q_1);
let _e338 = (_e337 * _e336);
let _e339 = floor(_e338);
c_6 = _e339;
let _e341 = ((_e338 - _e339) - vec2<f32>(0.5f, 0.5f));
let _e343 = c_6[0u];
let _e345 = c_6[1u];
let _e346 = (_e343 + _e345);
r_2 = (vec2<f32>(1f, 1f) - ((_e341 * 4f) * _e341));
let _e355 = r_2[1u];
let _e357 = r_2[0u];
let _e361 = r_2[0u];
let _e362 = r_2[1u];
let _e368 = (*q_1)[0u];
let _e371 = (*q_1)[1u];
param_54 = vec2<f32>((_e368 * 130f), (_e371 * 6f));
let _e374 = noise_f((&param_54));
let _e375 = (*q_1)[0u];
let _e378 = (*q_1)[1u];
param_55 = vec2<f32>(((_e375 * 6f) + 40f), (_e378 * 130f));
let _e381 = noise_f((&param_55));
let _e384 = fiPx;
param_56 = 0.38f;
param_57 = 0.1f;
param_58 = (_e336 * _e384);
let _e386 = fiS_f((&param_56), (&param_57), (&param_58));
let _e390 = fiPaper;
return (vec2<f32>(((mix((_e355 * (0.75f + (0.25f * _e357))), (_e361 * (0.75f + (0.25f * _e362))), (_e346 - (floor((_e346 / 2f)) * 2f))) - 0.62f) * _e386), ((_e374 + _e381) - 1f)) * (1f - (0.85f * _e390)));
}
fn fiRings_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_2: vec2<f32>;
var param_59: f32;
var weave_1: vec2<f32>;
var param_60: vec2<f32>;
var bend: vec2<f32>;
var param_61: vec2<f32>;
var param_62: vec2<f32>;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: vec2<f32>;
var param_68: vec2<f32>;
var param_69: vec2<f32>;
var param_70: vec2<f32>;
var param_71: f32;
var param_72: f32;
var here: vec4<f32>;
var param_73: vec2<f32>;
var param_74: i32;
var param_75: f32;
var param_76: f32;
var param_77: f32;
var param_78: f32;
var param_79: i32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: f32;
var param_84: vec2<f32>;
var param_85: vec2<f32>;
var large: array<vec3<f32>, 4>;
var x_3: vec2<f32>;
var h_2: vec2<f32>;
var param_86: vec2<f32>;
var g_1: vec2<f32>;
var param_87: vec2<f32>;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var d_2: vec2<f32>;
var param_91: f32;
var pl: vec2<f32>;
var param_92: vec2<f32>;
var param_93: f32;
var param_94: f32;
var param_95: f32;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: f32;
var param_103: f32;
var param_104: f32;
var param_105: f32;
var param_106: f32;
var param_107: f32;
var param_108: f32;
var param_109: f32;
var param_110: i32;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: i32;
var param_119: i32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: vec2<f32>;
var param_124: vec2<f32>;
var param_125: vec3<f32>;
var param_126: f32;
var phi_4303_: vec2<f32>;
var phi_4301_: i32;
var phi_4404_: f32;
var phi_4310_: f32;
var phi_4306_: vec2<f32>;
var phi_4309_: f32;
var phi_4307_: i32;
var phi_4339_: f32;
var phi_4329_: f32;
var phi_4322_: f32;
var phi_4313_: f32;
var phi_4355_: f32;
var phi_4338_: f32;
var phi_4328_: f32;
var phi_4321_: f32;
var phi_4312_: f32;
var phi_4318_: f32;
var phi_4316_: f32;
var phi_4324_: f32;
var phi_4331_: f32;
var phi_4348_: f32;
var phi_4360_: f32;
var phi_4362_: f32;
var phi_4381_: vec3<f32>;
var local_3: f32;
param_59 = -0.07f;
let _e405 = rot_f((&param_59));
let _e406 = (*p_6);
let _e407 = (_e405 * _e406);
q_2 = _e407;
param_60 = _e407;
let _e408 = fiWeave_f((&param_60));
weave_1 = _e408;
let _e409 = (_e407 * 2.1f);
param_61 = _e409;
let _e410 = noise_f((&param_61));
param_62 = (_e409 + vec2<f32>(17f, 17f));
let _e412 = noise_f((&param_62));
let _e414 = (vec2<f32>(_e410, _e412) - vec2<f32>(0.5f, 0.5f));
bend = _e414;
let _e416 = q_2[0u];
let _e419 = q_2[1u];
param_63 = vec2<f32>((_e416 * 70f), (_e419 * 9f));
let _e422 = noise_f((&param_63));
let _e423 = q_2[0u];
let _e425 = q_2[1u];
param_64 = vec2<f32>((_e423 * 9f), (_e425 * 70f));
let _e428 = noise_f((&param_64));
let _e430 = ((_e422 + _e428) - 1f);
param_65 = (_e407 * 8f);
let _e432 = noise_f((&param_65));
let _e433 = (_e432 - 0.5f);
let _e435 = given.uCue;
let _e440 = given.uTexture;
let _e442 = given.uMic;
param_66 = max(_e440, _e442);
let _e444 = fiRoot_f((&param_66));
let _e446 = fiGain;
let _e449 = fiCrisp;
let _e452 = ((0.3f + ((0.9f * _e444) * _e446)) * (1f - (0.85f * _e449)));
let _e453 = (_e407 * 4f);
param_67 = _e453;
let _e454 = noise_f((&param_67));
let _e455 = fiLamp;
param_68 = (_e453 + (_e455 * 0.12f));
let _e458 = noise_f((&param_68));
let _e461 = (_e407 * 11f);
param_69 = _e461;
let _e462 = noise_f((&param_69));
let _e463 = fiLamp;
param_70 = (_e461 + (_e463 * 0.2f));
let _e466 = noise_f((&param_70));
let _e470 = q_2[1u];
let _e472 = q_2[0u];
let _e476 = bend[0u];
let _e481 = weave_1[1u];
let _e489 = given.uTravel;
let _e494 = bend[0u];
let _e496 = bend[1u];
let _e503 = given.uOwn[2i];
let _e505 = mix(((((((_e470 + 0.5f) - (0.16f * _e472)) + (_e476 * 0.12f)) + (((_e430 * 0.02f) + (_e481 * 0.03f)) * _e452)) + (_e433 * 0.04f)) + (0.02f * sin((_e489 * 0.03f)))), (0.22f + (0.12f * ((_e494 + _e496) + _e433))), max(_e503, 0f));
let _e507 = given.uDrone;
param_71 = _e507;
let _e508 = fiRoot_f((&param_71));
let _e510 = fiGain;
let _e514 = given.uPad;
param_72 = _e514;
let _e515 = fiRoot_f((&param_72));
let _e517 = fiGain;
let _e520 = q_2[0u];
let _e523 = q_2[1u];
param_73 = vec2<f32>(((_e520 * 0.5263158f) + 0.5f), (0.5f - (_e523 * 0.9f)));
let _e527 = piece_f((&param_73));
here = _e527;
param_74 = 0i;
let _e528 = fiTint_f((&param_74));
let _e529 = fiSoft;
let _e531 = fiCrisp;
param_75 = _e505;
param_76 = (0.24f + ((0.36f * _e508) * _e510));
param_77 = ((0.4f * _e529) + (0.02f * (1f - (0.9f * _e531))));
let _e536 = fiSoak_f((&param_75), (&param_76), (&param_77));
param_78 = _e507;
let _e537 = fiRoot_f((&param_78));
let _e543 = here[3u];
let _e545 = fiGain;
param_79 = 1i;
let _e549 = fiTint_f((&param_79));
let _e550 = fiSoft;
let _e552 = fiCrisp;
param_80 = _e505;
param_81 = (0.3f + ((0.42f * _e515) * _e517));
param_82 = ((0.4f * _e550) + (0.03f * (1f - (0.9f * _e552))));
let _e557 = fiSoak_f((&param_80), (&param_81), (&param_82));
param_83 = _e514;
let _e559 = fiRoot_f((&param_83));
let _e566 = given.uRes[0u];
let _e569 = given.uRes[1u];
let _e572 = min(1f, ((_e566 / _e569) * 0.56179774f));
let _e573 = (1f - _e572);
let _e574 = fiBleed;
let _e578 = (_e407 + (_e414 * (0.03f + (0.1f * _e574))));
let _e579 = fiBleed;
phi_4303_ = _e578;
if (_e579 > 0f) {
let _e581 = fiBleed;
param_84 = _e453;
let _e583 = fbm_f((&param_84));
param_85 = (_e453 + vec2<f32>(9f, 9f));
let _e585 = fbm_f((&param_85));
phi_4303_ = (_e578 + ((vec2<f32>(_e583, _e585) - vec2<f32>(0.48f, 0.48f)) * (_e581 * 0.07f)));
}
let _e591 = phi_4303_;
large = array<vec3<f32>, 4>(vec3<f32>((-0.36f * _e572), (-0.03f - (0.1f * _e573)), mix(0.25f, 0.33f, _e572)), vec3<f32>((0.56f * _e572), (0.2f + (0.18f * _e573)), 0.145f), vec3<f32>(((0.4f * _e572) + (0.06f * _e573)), (-0.24f - (0.3f * _e573)), 0.085f), vec3<f32>((0.72f * _e572), (-0.1f + (0.22f * _e573)), mix(0.018f, 0.055f, _e572)));
let _e615 = given.uOwn[0i];
let _e617 = max(-(_e615), 0f);
let _e618 = max(_e615, 0f);
if (_e615 != 0f) {
phi_4301_ = 0i;
loop {
let _e623 = phi_4301_;
if (_e623 < 4i) {
if (_e623 == 0i) {
phi_4404_ = ((1f + (1.2f * _e617)) - (0.99f * _e618));
} else {
phi_4404_ = ((1f - (0.95f * _e617)) - (0.99f * _e618));
}
let _e635 = phi_4404_;
let _e638 = large[_e623][2u];
large[_e623][2u] = (_e638 * _e635);
continue;
} else {
break;
}
continuing {
phi_4301_ = (_e623 + 1i);
}
}
let _e644 = large[0i];
let _e646 = (_e644.xy * (1f - (0.6f * _e617)));
large[0i][0u] = _e646.x;
large[0i][1u] = _e646.y;
}
let _e654 = large[0i];
let _e656 = (_e591 - _e654.xy);
x_3 = _e656;
let _e657 = large[0i];
let _e661 = large[0i][2u];
let _e662 = length(_e656);
phi_4355_ = 0f;
phi_4338_ = 3f;
phi_4328_ = 1f;
phi_4321_ = _e661;
phi_4312_ = 1f;
if (_e662 > (_e661 * 1.3f)) {
let _e665 = (_e661 + 0.135f);
let _e669 = floor((((_e662 - _e665) * 12.820513f) + 0.5f));
let _e671 = (_e665 + (0.078f * _e669));
let _e674 = floor((_e671 * 76.624214f));
let _e676 = x_3[1u];
let _e678 = x_3[0u];
let _e682 = floor(((atan2(_e676, _e678) * 0.15915494f) * _e674));
param_86 = (vec2<f32>((_e682 - (floor((_e682 / _e674)) * _e674)), _e669) + vec2<f32>(5f, 5f));
let _e689 = hash22_f((&param_86));
h_2 = _e689;
let _e692 = h_2[0u];
let _e697 = ((((_e682 + 0.5f) + ((_e692 - 0.5f) * 0.14f)) / _e674) * 6.2831855f);
let _e699 = h_2[1u];
let _e711 = h_2[1u];
let _e714 = (2f * _e503);
phi_4310_ = ((((step(-0.5f, _e669) * step(_e669, (2.5f + (12f * _e618)))) * step(_e711, 0.97f)) * clamp((1f - _e714), 0f, 1f)) * clamp((1f + _e503), 0f, 1f));
phi_4306_ = (_e657.xy + (vec2<f32>(cos(_e697), sin(_e697)) * (_e671 + ((_e699 - 0.5f) * 0.008f))));
if (_e503 > 0.5f) {
g_1 = (_e591 * vec2<f32>(10.638298f, 10.638298f));
let _e724 = g_1[1u];
let _e725 = floor(_e724);
let _e732 = g_1[0u];
g_1[0u] = (_e732 + (0.5f * (_e725 - (floor((_e725 / 2f)) * 2f))));
let _e734 = g_1;
param_87 = (floor(_e734) + vec2<f32>(70f, 70f));
let _e737 = hash22_f((&param_87));
h_2 = _e737;
let _e738 = g_1;
let _e744 = g_1[1u];
let _e745 = floor(_e744);
let _e754 = h_2[1u];
phi_4310_ = (step(_e754, 0.97f) * clamp((_e714 - 1f), 0f, 1f));
phi_4306_ = ((((floor(_e738) + vec2<f32>(0.5f, 0.5f)) + ((_e737 - vec2<f32>(0.5f, 0.5f)) * 0.1f)) - vec2<f32>((0.5f * (_e745 - (floor((_e745 / 2f)) * 2f))), 0f)) * 0.094f);
}
let _e760 = phi_4310_;
let _e762 = phi_4306_;
x_3 = (_e591 - _e762);
let _e764 = h_2[0u];
let _e767 = h_2[0u];
let _e770 = h_2[1u];
phi_4309_ = _e760;
phi_4307_ = 1i;
loop {
let _e774 = phi_4309_;
let _e776 = phi_4307_;
phi_4339_ = ((_e767 * 60f) + 40f);
phi_4329_ = _e774;
phi_4322_ = (0.023f + (0.004f * _e764));
phi_4313_ = 0f;
if (_e776 < 4i) {
let _e780 = large[_e776][2u];
let _e786 = large[_e776];
let _e792 = large[_e776];
let _e796 = large[_e776][2u];
local_3 = (_e774 * step(((_e780 * 1.3f) + (0.03f * (1f - _e618))), length((_e762 - _e786.xy))));
if (length((_e591 - _e792.xy)) < (_e796 * 1.3f)) {
let _e799 = large[_e776];
x_3 = (_e591 - _e799.xy);
let _e802 = large[_e776][2u];
phi_4339_ = (21f + (f32(_e776) * 13f));
phi_4329_ = 1f;
phi_4322_ = _e802;
phi_4313_ = (0.15f + (3f * _e802));
break;
}
continue;
} else {
break;
}
continuing {
let _e1103 = local_3;
phi_4309_ = _e1103;
phi_4307_ = (_e776 + 1i);
}
}
let _e810 = phi_4339_;
let _e812 = phi_4329_;
let _e814 = phi_4322_;
let _e816 = phi_4313_;
phi_4355_ = fract((_e770 * 13f));
phi_4338_ = _e810;
phi_4328_ = _e812;
phi_4321_ = _e814;
phi_4312_ = _e816;
}
let _e818 = phi_4355_;
let _e820 = phi_4338_;
let _e822 = phi_4328_;
let _e824 = phi_4321_;
let _e826 = phi_4312_;
let _e827 = (_e826 <= 0f);
let _e828 = x_3;
let _e829 = length(_e828);
let _e832 = given.uOwn[1i];
let _e833 = (_e832 > 0f);
phi_4318_ = _e829;
if _e833 {
let _e835 = x_3[0u];
let _e837 = x_3[1u];
let _e841 = x_3[1u];
let _e842 = x_3[0u];
phi_4318_ = mix(_e829, (1.5f * max(abs((_e835 + (0.2f * _e837))), abs((_e841 - (0.2f * _e842))))), _e832);
}
let _e850 = phi_4318_;
if _e827 {
phi_4316_ = 1.6f;
} else {
phi_4316_ = mix(3.2f, 5.5f, _e826);
}
let _e853 = phi_4316_;
let _e854 = (_e850 / _e824);
phi_4324_ = _e854;
if _e827 {
let _e856 = x_3[0u];
let _e858 = x_3[1u];
let _e862 = x_3[1u];
phi_4324_ = (mix(_e854, ((abs((_e856 + (_e858 * 0.2f))) + abs(_e862)) / _e824), 0.45f) * 0.92f);
}
let _e869 = phi_4324_;
let _e870 = fiCrisp;
param_88 = (1.3f - (0.22f * _e870));
param_89 = 1f;
param_90 = _e869;
let _e873 = fiS_f((&param_88), (&param_89), (&param_90));
let _e874 = (_e873 * _e822);
let _e875 = x_3;
if _e833 {
let _e876 = x_3;
phi_4331_ = length(_e876);
} else {
phi_4331_ = _e850;
}
let _e879 = phi_4331_;
d_2 = (_e875 / vec2(max(_e879, 0.0001f)));
if (_e832 < 0f) {
param_91 = ((-2.4f * _e832) * min(_e869, 1.6f));
let _e887 = rot_f((&param_91));
let _e888 = d_2;
d_2 = (_e887 * _e888);
}
let _e890 = d_2;
param_92 = _e890;
param_93 = _e853;
param_94 = _e820;
let _e891 = fiPleats_f((&param_92), (&param_93), (&param_94));
pl = _e891;
let _e893 = pl[0u];
let _e897 = ((_e893 - 0.5f) * (1f - (0.35f * ((4f * _e435) * (1f - _e435)))));
let _e905 = weave_1[1u];
let _e911 = ((_e869 * (1f + ((_e897 * 0.22f) * (1f - (0.8f * max(_e832, 0f)))))) + (((0.02f * (_e430 + _e905)) * _e826) * _e452));
param_95 = 1.02f;
param_96 = select(0.9f, 0.7f, _e827);
param_97 = _e911;
let _e913 = fiS_f((&param_95), (&param_96), (&param_97));
let _e914 = (_e913 * _e822);
if (_e826 > 0.8f) {
phi_4348_ = 8f;
} else {
phi_4348_ = select(3f, 5f, (_e826 > 0.5f));
}
let _e919 = phi_4348_;
let _e923 = (fract(((_e911 * _e919) - 0.25f)) - 0.5f);
param_98 = clamp(select(_e911, _e818, _e827), 0f, 1f);
let _e928 = band_f((&param_98));
let _e930 = given.uTime;
param_99 = _e514;
let _e938 = fiRoot_f((&param_99));
let _e942 = fiGain;
let _e946 = given.uPhrase;
param_100 = _e946;
let _e947 = fiRoot_f((&param_100));
let _e949 = ((((0.12f + (0.05f * sin((((_e930 * 0.23f) - (_e911 * 5f)) + _e820)))) + (0.3f * _e938)) + ((0.5f * _e928) * _e942)) + (0.25f * _e947));
let _e950 = pl[0u];
param_101 = 0.3f;
param_102 = 0.72f;
param_103 = (_e950 + (0.12f * _e433));
let _e953 = fiS_f((&param_101), (&param_102), (&param_103));
let _e954 = fiSoft;
let _e957 = fiSoft;
if _e827 {
phi_4360_ = 1f;
} else {
phi_4360_ = (0.75f + (0.35f * _e826));
}
let _e966 = phi_4360_;
param_104 = (0.43f - (7f * _e954));
param_105 = (0.43f + (7f * _e957));
param_106 = ((((_e949 * (0.5f + (0.55f * _e953))) * _e966) + 0.32f) - (min((abs(_e923) * 2f), 0.84f) * 0.85f));
let _e972 = fiS_f((&param_104), (&param_105), (&param_106));
param_107 = 0.1f;
param_108 = 1f;
param_109 = _e911;
let _e973 = fiS_f((&param_107), (&param_108), (&param_109));
let _e976 = fiInk;
param_110 = 3i;
let _e980 = fiTint_f((&param_110));
param_111 = _e946;
let _e981 = fiRoot_f((&param_111));
param_112 = 0.1f;
param_113 = 0.17f;
param_114 = (_e911 + (0.2f * (1f - _e826)));
let _e992 = fiS_f((&param_112), (&param_113), (&param_114));
if _e827 {
let _e994 = fiInk;
param_115 = (0.14f + (0.3f * _e949));
param_116 = (0.02f + (0.2f * _e949));
param_117 = _e911;
let _e999 = fiS_f((&param_115), (&param_116), (&param_117));
let _e1004 = given.uKeys;
if (_e615 > 0f) {
phi_4362_ = _e615;
} else {
phi_4362_ = 0f;
}
let _e1009 = phi_4362_;
param_118 = 4i;
let _e1010 = fiTint_f((&param_118));
let _e1013 = given.uHits;
phi_4381_ = (((_e994 * _e999) * ((0.35f + (0.8f * _e949)) + _e1004)) + (((_e1010 * _e1009) * _e1013) * (0.2f + (0.6f * _e818))));
} else {
let _e1020 = given.uHits;
let _e1022 = (_e911 - (1.05f - _e1020));
param_119 = 4i;
let _e1024 = fiTint_f((&param_119));
phi_4381_ = ((((((_e976 * (0.12f + (0.5f * _e949))) + ((_e980 * (0.1f + (0.6f * _e981))) * _e953)) * _e972) * (0.45f + (0.55f * _e973))) * _e992) + (((_e1024 * _e1020) * exp(((_e1022 * -5f) * (_e1022 * 5f)))) * (0.3f + _e953)));
}
let _e1034 = phi_4381_;
let _e1039 = given.uSpace;
let _e1044 = fiInk;
let _e1049 = ((((_e528 * ((0.06f + (_e536 * (0.26f + (0.5f * _e537)))) + ((0.2f * _e543) * _e545))) + ((_e549 * _e557) * (0.1f + (0.36f * _e559)))) * (1f + ((_e874 * (0.25f + (1.4f * _e897))) * mix(0.6f, 1.4f, _e1039)))) + (((_e1044 * 0.16f) * _e874) * (0.4f + _e953)));
let _e1055 = d_2[1u];
let _e1058 = d_2[0u];
let _e1060 = fiLamp;
param_120 = 0f;
param_121 = 0.2f;
param_122 = _e911;
let _e1062 = fiS_f((&param_120), (&param_121), (&param_122));
let _e1063 = (_e874 * _e1062);
let _e1064 = pl[0u];
let _e1066 = pl[1u];
let _e1076 = d_2;
let _e1077 = fiLamp;
let _e1094 = (*p_6);
param_123 = _e1094;
param_124 = _e408;
param_125 = max(mix(_e1049, (_e1034 + (_e1049 * 0.1f)), vec3(_e914)), vec3<f32>(0f, 0f, 0f));
param_126 = ((((0.5f * (_e454 - _e458)) + (0.25f * (_e462 - _e466))) + (((((_e1064 - _e1066) * dot(vec2<f32>(-(_e1055), _e1058), _e1060)) * _e1063) * mix(0.25f, 1f, _e826)) * (1f + (1.2f * _e435)))) + (((dot(_e1076, _e1077) * _e1063) * clamp((0.3f + (2f * _e826)), 0f, 1f)) * ((0.12f * exp((-(_e869) * _e869))) + ((0.07f * _e923) * _e914))));
let _e1095 = fiCloth_f((&param_123), (&param_124), (&param_125), (&param_126));
return _e1095;
}
fn fiTriangles_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var q_3: vec2<f32>;
var param_127: f32;
var param_128: vec2<f32>;
var param_129: vec2<f32>;
var param_130: vec2<f32>;
var e: vec2<f32>;
var param_131: f32;
var id: vec3<f32>;
var fr: vec3<f32>;
var b_1: vec3<f32>;
var w_1: vec3<f32>;
var h_3: vec3<f32>;
var param_132: vec2<f32>;
var param_133: vec2<f32>;
var param_134: vec2<f32>;
var mid: vec2<f32>;
var param_135: vec2<f32>;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var here_1: vec4<f32>;
var param_139: vec2<f32>;
var param_140: vec2<f32>;
var param_141: vec2<f32>;
var param_142: vec2<f32>;
var param_143: vec2<f32>;
var param_144: f32;
var param_145: vec2<f32>;
var param_146: f32;
var param_147: f32;
var param_148: i32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: i32;
var param_154: f32;
var param_155: f32;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: i32;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var ray: vec3<f32>;
var param_171: f32;
var param_172: i32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var tilt: vec3<f32>;
var param_177: vec2<f32>;
var param_178: vec2<f32>;
var param_179: vec2<f32>;
var param_180: vec2<f32>;
var param_181: vec2<f32>;
var param_182: vec2<f32>;
var param_183: vec3<f32>;
var param_184: f32;
var phi_4290_: f32;
var phi_4292_: vec2<f32>;
var phi_4293_: vec2<f32>;
var phi_4294_: vec2<f32>;
var phi_4295_: vec2<f32>;
var phi_4296_: vec3<f32>;
var phi_1411_: bool;
var phi_4300_: f32;
param_127 = 0.12f;
let _e396 = rot_f((&param_127));
let _e397 = (*p_7);
let _e398 = (_e396 * _e397);
q_3 = _e398;
param_128 = _e398;
let _e399 = fiWeave_f((&param_128));
let _e401 = given.uTravel;
let _e406 = vec2<f32>(sin((_e401 * 0.041f)), cos((_e401 * 0.033f)));
let _e410 = (_e398 * 2.3f);
param_129 = _e410;
let _e411 = noise_f((&param_129));
param_130 = (_e410 + vec2<f32>(17f, 17f));
let _e413 = noise_f((&param_130));
let _e415 = (vec2<f32>(_e411, _e413) - vec2<f32>(0.5f, 0.5f));
let _e416 = fiBleed;
let _e420 = (((_e398 + (_e406 * 0.07f)) + vec2<f32>(0.03f, 0.05f)) + (_e415 * (0.03f + (0.14f * _e416))));
let _e423 = given.uOwn[0i];
if (_e423 == 0f) {
phi_4290_ = 0.37f;
} else {
phi_4290_ = (0.37f * exp2((-1.15f * _e423)));
}
let _e429 = phi_4290_;
let _e432 = given.uOwn[2i];
phi_4292_ = _e420;
if (_e432 > 0f) {
let _e434 = (_e398 - vec2<f32>(0.05f, -0.74f));
e = _e434;
let _e436 = e[0u];
let _e438 = e[1u];
phi_4292_ = mix(_e420, ((vec2<f32>((atan2(_e436, _e438) * 0.95f), ((length(_e434) - 0.74f) * 0.7f)) + (_e415 * 0.03f)) + (_e406 * 0.06f)), vec2(_e432));
}
let _e452 = phi_4292_;
phi_4293_ = _e452;
if (_e432 < 0f) {
let _e456 = length((_e398 - vec2<f32>(0.06f, 0.02f)));
param_131 = ((-2.6f * _e432) * exp((_e456 * -2.6f)));
let _e461 = rot_f((&param_131));
phi_4293_ = (_e461 * _e452);
}
let _e464 = phi_4293_;
let _e467 = given.uOwn[1i];
phi_4294_ = _e464;
if (_e467 > 0f) {
phi_4294_ = (_e464 * exp2((vec2<f32>(0.75f, -1.1f) * _e467)));
}
let _e473 = phi_4294_;
phi_4295_ = _e473;
if (_e467 < 0f) {
let _e476 = q_3[1u];
let _e482 = (abs((fract(((_e476 * 2.2f) + 0.3f)) - 0.5f)) - 0.25f);
let _e486 = q_3[0u];
phi_4295_ = (_e473 + (vec2<f32>((_e482 * 0.44f), (0.12f * (abs((fract((_e486 * 1.6f)) - 0.5f)) - 0.25f))) * _e467));
}
let _e497 = phi_4295_;
let _e502 = (vec3<f32>(_e497.y, dot(_e497, vec2<f32>(-0.8660254f, -0.5f)), dot(_e497, vec2<f32>(0.8660254f, -0.5f))) * vec3<f32>(2.7027028f, 2.7027028f, 2.7027028f));
phi_4296_ = _e502;
if (_e423 != 0f) {
phi_4296_ = (_e502 * (0.37f / _e429));
}
let _e507 = phi_4296_;
let _e508 = floor(_e507);
id = _e508;
let _e509 = (_e507 - _e508);
fr = _e509;
let _e511 = fr[0u];
let _e513 = fr[1u];
let _e516 = fr[2u];
let _e518 = step(1.5f, ((_e511 + _e513) + _e516));
let _e519 = (vec3<f32>(1f, 1f, 1f) - _e509);
let _e521 = mix(_e509, _e519, vec3(_e518));
b_1 = _e521;
let _e523 = id[0u];
let _e525 = id[1u];
let _e527 = ((_e523 - _e525) + 3f);
let _e531 = (_e527 - (floor((_e527 / 3f)) * 3f));
let _e533 = (_e531 + mix(1f, 2f, _e518));
let _e541 = (vec3<f32>((_e533 - (floor((_e533 / 3f)) * 3f)), (_e531 + mix(2f, 1f, _e518)), _e531) + vec3<f32>(0.5f, 0.5f, 0.5f));
let _e545 = (_e541 - (floor((_e541 / vec3<f32>(3f, 3f, 3f))) * vec3<f32>(3f, 3f, 3f)));
w_1[0u] = dot(_e521, step(_e545, vec3<f32>(1f, 1f, 1f)));
w_1[1u] = dot(_e521, (step(vec3<f32>(1f, 1f, 1f), _e545) * step(_e545, vec3<f32>(2f, 2f, 2f))));
let _e554 = w_1[0u];
let _e556 = w_1[1u];
w_1[2u] = ((1f - _e554) - _e556);
param_132 = (_e508.xy + vec2((_e518 * 7.7f)));
let _e563 = hash21_f((&param_132));
param_133 = ((_e508.yz + vec2<f32>(3.1f, 3.1f)) + vec2((_e518 * 5.3f)));
let _e569 = hash21_f((&param_133));
param_134 = ((_e508.zx + vec2<f32>(9.4f, 9.4f)) + vec2((_e518 * 2.9f)));
let _e575 = hash21_f((&param_134));
h_3 = vec3<f32>(_e563, _e569, _e575);
let _e577 = id[0u];
let _e578 = mix(0.333f, 0.667f, _e518);
let _e581 = id[1u];
let _e586 = id[2u];
let _e591 = (((((vec2<f32>(0f, 1f) * (_e577 + _e578)) + (vec2<f32>(-0.8660254f, -0.5f) * (_e581 + _e578))) + (vec2<f32>(0.8660254f, -0.5f) * (_e586 + _e578))) * _e429) * 0.6667f);
mid = _e591;
param_135 = ((_e591 * 1.7f) + vec2<f32>(4f, 4f));
let _e594 = noise_f((&param_135));
let _e595 = fiPx;
let _e598 = b_1[0u];
let _e600 = b_1[1u];
let _e603 = b_1[2u];
param_136 = 0f;
param_137 = (2.5f * _e595);
param_138 = (min(min(_e598, _e600), _e603) * _e429);
let _e606 = fiS_f((&param_136), (&param_137), (&param_138));
let _e607 = h_3;
h_3 = mix(vec3<f32>(0.5f, 0.5f, 0.5f), _e607, vec3(_e606));
let _e611 = h_3[0u];
let _e617 = (*p_7);
let _e622 = mid[0u];
let _e626 = mid[1u];
param_139 = vec2<f32>(((_e622 * 0.5263158f) + 0.5f), (0.5f - (_e626 * 0.9f)));
let _e630 = piece_f((&param_139));
here_1 = _e630;
let _e631 = (_e467 != 0f);
phi_1411_ = _e631;
if !(_e631) {
phi_1411_ = (_e432 != 0f);
}
let _e635 = phi_1411_;
if _e635 {
let _e637 = (*p_7)[0u];
let _e641 = (*p_7)[1u];
param_140 = vec2<f32>(((_e637 * 0.5263158f) + 0.5f), (0.5f - (_e641 * 0.9f)));
let _e645 = piece_f((&param_140));
here_1 = _e645;
}
let _e647 = here_1[3u];
let _e649 = fiGain;
let _e652 = max(((((0.5f + (0.4f * _e611)) + (0.9f * (_e594 - 0.5f))) - (0.25f * dot(_e617, vec2<f32>(-0.5f, 0.8f)))) + ((0.4f * _e647) * _e649)), 0.15f);
let _e654 = given.uCue;
let _e658 = h_3;
let _e668 = w_1;
w_1 = max((_e668 + (((_e658 - vec3(dot(_e658, vec3<f32>(0.3333f, 0.3333f, 0.3333f)))) * 0.05f) + ((vec3<f32>(0.05f, -0.03f, -0.02f) * ((4f * _e654) * (1f - _e654))) * ((2f * _e518) - 1f)))), vec3<f32>(0f, 0f, 0f));
let _e672 = q_3[0u];
let _e675 = q_3[1u];
param_141 = vec2<f32>((_e672 * 70f), (_e675 * 9f));
let _e678 = noise_f((&param_141));
let _e679 = q_3[0u];
let _e681 = q_3[1u];
param_142 = vec2<f32>((_e679 * 9f), (_e681 * 70f));
let _e684 = noise_f((&param_142));
param_143 = (_e398 * 9f);
let _e688 = noise_f((&param_143));
let _e691 = given.uTexture;
let _e693 = given.uMic;
param_144 = max(_e691, _e693);
let _e695 = fiRoot_f((&param_144));
let _e697 = fiGain;
let _e701 = fiCrisp;
let _e706 = fiCrisp;
let _e710 = (((((_e678 + _e684) - 1f) * (0.03f + ((0.07f * _e695) * _e697))) * (1f - (0.9f * _e701))) + (((_e688 - 0.5f) * 0.07f) * (1f - (0.8f * _e706))));
let _e711 = fiBleed;
phi_4300_ = _e710;
if (_e711 > 0f) {
let _e713 = fiBleed;
param_145 = ((_e398 * 3.4f) + (_e415 * 2f));
let _e718 = fbm_f((&param_145));
phi_4300_ = (_e710 + ((_e713 * 0.45f) * (_e718 - 0.48f)));
}
let _e723 = phi_4300_;
let _e734 = w_1[1u];
let _e735 = w_1[1u];
let _e736 = w_1[2u];
let _e739 = (_e734 / ((_e735 + _e736) + 0.0001f));
let _e740 = (_e739 * 15.999f);
let _e743 = ((fract(_e740) * 2f) - 1f);
let _e748 = given.uBands[i32(clamp(_e740, 0f, 15f))];
let _e750 = fiGain;
let _e755 = ((0.02f + ((0.2f * _e748) * _e750)) * (1f - (_e743 * _e743)));
let _e757 = given.uDrone;
param_146 = _e757;
let _e758 = fiRoot_f((&param_146));
let _e760 = fiGain;
let _e768 = given.uPad;
param_147 = _e768;
let _e769 = fiRoot_f((&param_147));
let _e771 = fiGain;
param_148 = 0i;
let _e777 = fiTint_f((&param_148));
let _e778 = w_1[0u];
param_149 = (_e778 + _e723);
param_150 = (((0.07f + ((0.3f * _e758) * _e760)) * _e652) + _e755);
let _e780 = fiSoft;
param_151 = _e780;
let _e781 = fiSoak_f((&param_149), (&param_150), (&param_151));
param_152 = _e757;
let _e783 = fiRoot_f((&param_152));
param_153 = 1i;
let _e788 = fiTint_f((&param_153));
let _e789 = w_1[1u];
param_154 = (_e789 + _e723);
param_155 = ((((0.02f + (0.03f * (0.5f + (0.5f * sin(((_e401 * 0.013f) + 2.6f)))))) + ((0.3f * _e769) * _e771)) * _e652) + (_e755 * 0.5f));
let _e791 = fiSoft;
param_156 = _e791;
let _e792 = fiSoak_f((&param_154), (&param_155), (&param_156));
param_157 = _e768;
let _e794 = fiRoot_f((&param_157));
let _e800 = w_1[1u];
let _e801 = w_1[1u];
let _e803 = w_1[1u];
let _e804 = w_1[2u];
let _e807 = w_1[2u];
let _e808 = w_1[2u];
let _e812 = w_1[0u];
let _e813 = w_1[0u];
let _e815 = w_1[0u];
let _e816 = w_1[1u];
let _e819 = w_1[1u];
let _e820 = w_1[1u];
let _e823 = sqrt((((_e812 * _e813) + (_e815 * _e816)) + (_e819 * _e820)));
let _e828 = (0.5f + (0.5f * cos((_e739 * 18.849556f))));
let _e833 = given.uLevel;
param_158 = _e833;
let _e834 = fiRoot_f((&param_158));
let _e843 = fiInk;
param_159 = (sqrt((((_e800 * _e801) + (_e803 * _e804)) + (_e807 * _e808))) + (_e723 * 1.3f));
param_160 = ((((0.2f + (0.12f * (0.5f + (0.5f * sin(((_e401 * 0.017f) + 0.6f)))))) + (0.22f * _e834)) * (0.5f + (0.5f * (_e828 * _e828)))) * (0.6f + (0.5f * _e652)));
let _e846 = fiSoft;
param_161 = _e846;
let _e847 = fiSoak_f((&param_159), (&param_160), (&param_161));
param_162 = _e757;
let _e849 = fiRoot_f((&param_162));
let _e860 = (0.5f + (0.5f * cos(((_e823 + (_e723 * 0.25f)) * 62f))));
let _e861 = (_e860 * _e860);
param_163 = 0.52f;
param_164 = 0.4f;
param_165 = _e823;
let _e862 = fiS_f((&param_163), (&param_164), (&param_165));
let _e864 = given.uPhrase;
let _e866 = given.uKeys;
param_166 = max(_e864, (0.8f * _e866));
let _e869 = fiRoot_f((&param_166));
let _e870 = fiGain;
param_167 = 3i;
let _e872 = fiTint_f((&param_167));
let _e882 = w_1[0u];
let _e883 = w_1[1u];
let _e884 = w_1[2u];
let _e889 = fiSoft;
let _e891 = fiSoft;
let _e894 = h_3[2u];
param_168 = (0.1f - _e889);
param_169 = (0.1f + _e891);
param_170 = ((min(_e882, min(_e883, _e884)) + (_e723 * 0.5f)) - (0.07f * _e894));
let _e897 = fiS_f((&param_168), (&param_169), (&param_170));
let _e903 = given.uTime;
let _e910 = vec2<f32>((0.45f * sin((_e903 * 0.13f))), (0.2f * cos((_e903 * 0.17f))));
let _e911 = (*p_7);
let _e913 = (*p_7);
let _e915 = dot((_e911 - _e910), (_e913 - _e910));
let _e921 = (_e521 - vec3<f32>(0.3333f, 0.3333f, 0.3333f));
ray = abs(_e921);
let _e926 = ray[0u];
let _e928 = ray[1u];
let _e930 = ray[2u];
let _e933 = ray[0u];
let _e934 = ray[1u];
let _e936 = ray[2u];
let _e940 = ((max(_e926, max(_e928, _e930)) / (((_e933 + _e934) + _e936) + 0.0001f)) - 0.5f);
let _e944 = given.uHits;
let _e945 = (1f - _e944);
param_171 = _e945;
let _e946 = fiRoot_f((&param_171));
param_172 = 4i;
let _e950 = fiTint_f((&param_172));
let _e951 = fiInk;
param_173 = _e945;
let _e957 = fiRoot_f((&param_173));
let _e960 = fiSoft;
param_174 = (((length(_e921) * 0.816f) * (1.25f - ((_e940 * 1.8f) * _e946))) + (_e723 * 1.6f));
param_175 = (0.12f + (0.2f * _e957));
param_176 = (_e960 * 1.5f);
let _e962 = fiSoak_f((&param_174), (&param_175), (&param_176));
let _e967 = (min(_e509, _e519) * _e429);
let _e971 = (_e508 + step(vec3<f32>(0.5f, 0.5f, 0.5f), _e509));
let _e983 = fiLamp;
let _e985 = fiLamp;
let _e987 = fiLamp;
tilt = ((((sign((_e509 - vec3<f32>(0.5f, 0.5f, 0.5f))) * (vec3<f32>(1f, 1f, 1f) - ((_e971 - (floor((_e971 / vec3<f32>(2f, 2f, 2f))) * vec3<f32>(2f, 2f, 2f))) * 2f))) * exp((_e967 * vec3<f32>(-33.333336f, -33.333336f, -33.333336f)))) * vec3<f32>(_e983.y, dot(vec2<f32>(-0.8660254f, -0.5f), _e985), dot(vec2<f32>(0.8660254f, -0.5f), _e987))) * vec3<f32>(0.16f, 0.1f, 0.1f));
let _e993 = tilt[0u];
let _e995 = tilt[1u];
let _e998 = tilt[2u];
let _e1004 = h_3[1u];
let _e1009 = fiPx;
let _e1011 = fiPx;
let _e1022 = (_e398 * 4f);
param_177 = _e1022;
let _e1023 = noise_f((&param_177));
let _e1024 = fiLamp;
param_178 = (_e1022 + (_e1024 * 0.12f));
let _e1027 = noise_f((&param_178));
let _e1030 = (_e398 * 11f);
param_179 = _e1030;
let _e1031 = noise_f((&param_179));
let _e1032 = fiLamp;
param_180 = (_e1030 + (_e1032 * 0.2f));
let _e1035 = noise_f((&param_180));
let _e1040 = (*p_7);
param_181 = _e1040;
param_182 = _e399;
param_183 = ((max(((((((_e777 * _e781) * (0.28f + (0.75f * _e783))) * _e652) + (((_e788 * _e792) * (0.14f + (0.75f * _e794))) * _e652)) + (((_e843 * _e847) * (0.4f + (0.9f * _e849))) * _e652)) + (((_e872 * _e862) * ((((_e861 - 0.45f) * 0.9f) * (_e869 * _e870)) + (0.05f * _e861))) * _e652)), vec3<f32>(0f, 0f, 0f)) * (1f - (0.9f * _e897))) + (((((_e950 + _e951) * _e944) * (0.12f + (0.88f * exp((_e915 * -7f))))) * _e962) * 0.6f));
param_184 = ((((((_e993 + _e995) + _e998) * (1f + (1.3f * _e654))) + ((_e1004 - 0.5f) * 0.04f)) + (dot(exp(((-(_e967) * _e967) / vec3((0.000002f + ((3f * _e1009) * _e1011))))), vec3<f32>(0.1f, 0.06f, 0.06f)) * (1f + (_e654 * 2f)))) + ((0.5f * (_e1023 - _e1027)) + (0.2f * (_e1031 - _e1035))));
let _e1041 = fiCloth_f((&param_181), (&param_182), (&param_183), (&param_184));
return _e1041;
}
fn hash11_f(n_1: ptr<function, f32>) -> f32 {
let _e327 = (*n_1);
return fract((sin((_e327 * 127.1f)) * 43758.547f));
}
fn fiLay_f(p_8: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_185: vec2<f32>;
var a_2: vec2<f32>;
var param_186: f32;
var param_187: vec2<f32>;
var param_188: vec2<f32>;
var param_189: f32;
var param_190: f32;
var k_1: vec2<f32>;
var param_191: vec2<f32>;
var in: vec2<f32>;
var e_1: vec2<f32>;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var phi_4409_: f32;
let _e347 = given.uOwn[6i];
if (_e347 > 0f) {
let _e350 = (*p_8)[0u];
let _e352 = (*p_8)[0u];
let _e358 = (*p_8);
param_185 = ((_e358 * vec2<f32>(2f, 0.8f)) + vec2<f32>(3f, 3f));
let _e361 = noise_f((&param_185));
let _e365 = given.uTime;
let _e368 = (*p_8)[1u];
let _e373 = ((((_e350 * 10f) + (1.1f * sin(((_e352 * 4.3f) + 1f)))) + (1.6f * _e361)) + (0.25f * sin(((_e365 * 0.17f) + (_e368 * 2f)))));
let _e374 = (*p_8)[1u];
let _e377 = (_e347 * (0.65f - (0.5f * _e374)));
let _e378 = sin(_e373);
let _e392 = fiLit;
fiLit = (_e392 + (_e377 * (((0.27f * _e378) - (0.42f * (1f - smoothstep(-1f, 0.2f, sin((_e373 + 0.9f)))))) + (0.1f * sin(((_e373 * 2f) + 1f))))));
let _e397 = (*p_8)[0u];
(*p_8)[0u] = (_e397 + ((0.05f * _e377) * cos(_e373)));
let _e401 = (*p_8)[1u];
(*p_8)[1u] = (_e401 - ((0.02f * _e377) * _e378));
}
if (_e347 < 0f) {
let _e406 = (*p_8)[1u];
let _e410 = (*p_8)[1u];
let _e413 = fiLit;
fiLit = (_e413 + ((0.3f * _e347) * (_e410 - 0.1f)));
let _e416 = (*p_8)[0u];
let _e417 = (*p_8)[1u];
(*p_8) = ((vec2<f32>(_e416, (_e417 + (0.1f * _e347))) / vec2(max((1f + ((1.15f * _e347) * _e406)), 0.2f))) * mix(1f, 0.85f, -(_e347)));
}
let _e429 = given.uOwn[7i];
if (_e429 < 0f) {
param_186 = 0.03f;
let _e431 = rot_f((&param_186));
let _e432 = (*p_8);
let _e434 = (*p_8);
param_187 = (_e434 * 9f);
let _e436 = noise_f((&param_187));
let _e437 = (*p_8);
param_188 = ((_e437 * 9f) + vec2<f32>(5f, 5f));
let _e440 = noise_f((&param_188));
a_2 = ((_e431 * _e432) + ((vec2<f32>(_e436, _e440) - vec2<f32>(0.5f, 0.5f)) * 0.004f));
let _e446 = a_2[1u];
let _e449 = floor(((_e446 * 3.448276f) + 0.35f));
param_189 = (_e449 + 3f);
let _e451 = hash11_f((&param_189));
param_190 = ((_e449 * 1.7f) + 9f);
let _e454 = hash11_f((&param_190));
let _e456 = (0.34f + (0.3f * _e454));
let _e458 = a_2[0u];
param_191 = (vec2<f32>(floor(((_e458 / _e456) + _e451)), _e449) + vec2<f32>(11f, 11f));
let _e464 = hash22_f((&param_191));
k_1 = _e464;
let _e465 = a_2[0u];
let _e470 = a_2[1u];
let _e475 = vec2<f32>((fract(((_e465 / _e456) + _e451)) * _e456), (fract(((_e470 * 3.448276f) + 0.35f)) * 0.29f));
in = _e475;
e_1 = min(_e475, (vec2<f32>(_e456, 0.29f) - _e475));
let _e480 = e_1[0u];
let _e482 = e_1[1u];
let _e483 = min(_e480, _e482);
let _e484 = e_1[0u];
let _e485 = e_1[1u];
if (_e484 < _e485) {
let _e488 = in[1u];
phi_4409_ = _e488;
} else {
let _e490 = in[0u];
phi_4409_ = _e490;
}
let _e492 = phi_4409_;
let _e493 = -(_e429);
let _e495 = k_1[0u];
fiTone = ((_e493 * (_e495 - 0.45f)) * 1.1f);
let _e500 = k_1[1u];
param_192 = 0.0022f;
param_193 = 0.001f;
param_194 = abs((_e483 - 0.014f));
let _e518 = fiS_f((&param_192), (&param_193), (&param_194));
param_195 = 0.3f;
param_196 = 0.24f;
param_197 = abs((fract((_e492 * 45.454544f)) - 0.5f));
let _e524 = fiS_f((&param_195), (&param_196), (&param_197));
let _e528 = fiLit;
fiLit = (_e528 + (_e493 * ((((0.09f * (_e500 - 0.5f)) - (0.3f * exp(((-(_e483) * _e483) * 83333.33f)))) + (0.1f * exp((((0.006f - _e483) * (_e483 - 0.006f)) * 100000f)))) + ((0.35f * _e518) * _e524))));
let _e530 = k_1[1u];
param_198 = ((_e493 * (_e530 - 0.5f)) * 2.2f);
let _e534 = rot_f((&param_198));
let _e535 = (*p_8);
(*p_8) = ((_e534 * _e535) + (((_e464 - vec2<f32>(0.5f, 0.5f)) * _e493) * 1.4f));
}
let _e541 = (*p_8);
return _e541;
}
fn render_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_199: vec2<f32>;
var param_200: vec2<f32>;
var param_201: vec2<f32>;
var phi_3676_: bool;
var phi_4410_: vec3<f32>;
let _e331 = given.uTravel;
let _e335 = (2.27f + (0.45f * sin((_e331 * 0.05f))));
fiLamp = vec2<f32>(cos(_e335), sin(_e335));
let _e340 = given.uEnergy;
fiGain = (0.75f + (0.55f * _e340));
let _e345 = given.uRes[1u];
fiPx = (1f / _e345);
let _e348 = given.uTone;
let _e351 = given.uSpace;
fiSoft = (mix(0.05f, 0.018f, _e348) * mix(0.8f, 1.2f, _e351));
fiInk = vec3<f32>(1.95f, 1.3f, 0.7f);
let _e356 = given.uOwn[3i];
fiPaper = max(_e356, 0f);
fiSack = max(-(_e356), 0f);
let _e362 = given.uOwn[4i];
fiCrisp = max(_e362, 0f);
fiBleed = max(-(_e362), 0f);
let _e368 = given.uOwn[5i];
fiOther = abs(_e368);
fiTone = 0f;
fiLit = 0f;
let _e372 = given.uOwn[7i];
fiThread = max(-(_e372), 0f);
if (_e362 != 0f) {
let _e376 = fiCrisp;
let _e379 = fiBleed;
let _e382 = fiSoft;
fiSoft = (_e382 * ((1f - (0.75f * _e376)) + (2.2f * _e379)));
}
let _e384 = fiOther;
if (_e384 > 0f) {
let _e386 = fiInk;
let _e389 = given.uKind[0i];
let _e393 = fiOther;
fiInk = mix(_e386, (((vec3<f32>(1f, 1f, 1f) - _e389) * 2.2f) + vec3<f32>(0.05f, 0.05f, 0.05f)), vec3(_e393));
}
let _e398 = given.uOwn[6i];
let _e399 = (_e398 != 0f);
phi_3676_ = _e399;
if !(_e399) {
phi_3676_ = (_e372 < 0f);
}
let _e403 = phi_3676_;
if _e403 {
let _e404 = (*p_9);
param_199 = _e404;
let _e405 = fiLay_f((&param_199));
(*p_9) = _e405;
}
let _e407 = given.uVar;
if (_e407 < 0.5f) {
let _e409 = (*p_9);
param_200 = _e409;
let _e410 = fiTriangles_f((&param_200));
phi_4410_ = _e410;
} else {
let _e411 = (*p_9);
param_201 = _e411;
let _e412 = fiRings_f((&param_201));
phi_4410_ = _e412;
}
let _e414 = phi_4410_;
return _e414;
}
fn worldStand_f(p_10: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_202: f32;
var phi_4411_: f32;
let _e330 = given.uStand[0u];
param_202 = _e330;
let _e331 = rot_f((&param_202));
let _e332 = (*p_10);
(*p_10) = (_e331 * _e332);
let _e336 = given.uBend[0u];
if (_e336 > 1.5f) {
let _e338 = (6.2831855f / _e336);
let _e339 = (*p_10);
let _e340 = length(_e339);
if (_e340 > 0.00001f) {
let _e343 = (*p_10)[1u];
let _e345 = (*p_10)[0u];
phi_4411_ = atan2(_e343, _e345);
} else {
phi_4411_ = 0f;
}
let _e348 = phi_4411_;
let _e355 = abs(((_e348 - (floor((_e348 / _e338)) * _e338)) - (3.1415927f / _e336)));
(*p_10) = (vec2<f32>(cos(_e355), sin(_e355)) * _e340);
}
let _e362 = given.uBend[1u];
let _e364 = (*p_10);
let _e365 = (*p_10);
let _e370 = (*p_10);
(*p_10) = (_e370 * max(0.2f, (1f + ((0.55f * _e362) * dot(_e364, _e365)))));
let _e374 = given.uBend[2u];
let _e377 = (*p_10)[1u];
let _e380 = given.uTime;
let _e384 = (*p_10)[1u];
let _e392 = (*p_10)[0u];
let _e397 = (*p_10)[0u];
let _e406 = (*p_10);
(*p_10) = (_e406 + (vec2<f32>((sin(((_e377 * 9f) + (_e380 * 0.53f))) + (0.6f * sin(((_e384 * 21f) - (_e380 * 0.71f))))), (sin(((_e392 * 8f) - (_e380 * 0.47f))) + (0.6f * sin(((_e397 * 19f) + (_e380 * 0.67f)))))) * (0.02f * _e374)));
let _e408 = (*p_10);
let _e411 = given.uStand[3u];
let _e415 = given.uStand;
return ((_e408 / vec2(_e411)) + _e415.yz);
}
fn main_1() {
var param_203: vec2<f32>;
var param_204: vec2<f32>;
var param_205: vec3<f32>;
var param_206: vec2<f32>;
var param_207: vec3<f32>;
var param_208: f32;
var param_209: vec3<f32>;
var param_210: vec2<f32>;
var phi_4284_: vec2<f32>;
var phi_4285_: vec3<f32>;
let _e335 = gl_FragCoord_1[0u];
let _e338 = given.uRes[1u];
let _e340 = gl_FragCoord_1[1u];
let _e342 = gl_FragCoord_1;
let _e347 = vec4<f32>(_e335, (_e338 - _e340), _e342.z, _e342.w).xy;
let _e349 = given.uRes;
let _e353 = ((_e347 - (_e349 * 0.5f)) / vec2(_e338));
let _e355 = given.uSize;
let _e358 = (_e353 / vec2((0.5f + _e355)));
let _e360 = given.uWorld;
let _e361 = (_e360 > 0.5f);
phi_4284_ = _e358;
if _e361 {
param_203 = _e358;
let _e362 = worldStand_f((&param_203));
phi_4284_ = _e362;
}
let _e364 = phi_4284_;
param_204 = _e364;
let _e365 = render_f((&param_204));
let _e366 = max(_e365, vec3<f32>(0f, 0f, 0f));
phi_4285_ = _e366;
if _e361 {
param_205 = _e366;
param_206 = _e353;
let _e367 = worldColour_f((&param_205), (&param_206));
phi_4285_ = _e367;
}
let _e369 = phi_4285_;
param_207 = _e369;
let _e371 = given.uHue;
param_208 = _e371;
let _e372 = hueShift_f((&param_207), (&param_208));
param_209 = _e372;
let _e373 = grade_f((&param_209));
let _e375 = given.uTime;
param_210 = (_e347 + vec2((fract(_e375) * 91.7f)));
let _e380 = hash21_f((&param_210));
let _e385 = clamp((_e373 + vec3(((_e380 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e385.x, _e385.y, _e385.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
