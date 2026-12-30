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
var<private> fTwist: f32;
var<private> fNarrow: f32;
var<private> fBroad: f32;
var<private> fFrill: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> fDay: f32;
var<private> fDown: f32;
var<private> fLow: f32;
var<private> fNight: f32;
var<private> fPale: f32;
var<private> fWater: f32;
var<private> fRows: f32;
var<private> fClump: f32;
var<private> fInk: f32;
var<private> fGlass: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e361 = (*p);
(*p) = fract((_e361 * vec2<f32>(105.354f, 406.228f)));
let _e364 = (*p);
let _e365 = (*p);
let _e368 = (*p);
(*p) = (_e368 + vec2(dot(_e364, (_e365 + vec2<f32>(47.04f, 47.04f)))));
let _e372 = (*p)[0u];
let _e374 = (*p)[1u];
return fract((_e372 * _e374));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e361 = (*c);
let _e369 = (*c)[2u];
let _e373 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e361.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e373)) * _e369);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e363 = (*c_1);
let _e368 = (*c_1);
let _e374 = (*c_1)[2u];
let _e376 = (*c_1)[1u];
let _e379 = mix(vec4<f32>(_e363.z, _e363.y, -1f, 0.6666667f), vec4<f32>(_e368.y, _e368.z, 0f, -0.33333334f), vec4(step(_e374, _e376)));
q = _e379;
let _e382 = (*c_1)[0u];
let _e387 = (*c_1)[0u];
let _e392 = q[0u];
let _e393 = (*c_1)[0u];
r = mix(vec4<f32>(_e379.x, _e379.y, _e379.w, _e382), vec4<f32>(_e387, _e379.y, _e379.z, _e379.x), vec4(step(_e392, _e393)));
let _e398 = r[0u];
let _e400 = r[3u];
let _e402 = r[1u];
let _e404 = (_e398 - min(_e400, _e402));
let _e406 = r[2u];
let _e407 = r[3u];
let _e408 = r[1u];
let _e415 = r[0u];
let _e418 = r[0u];
return vec3<f32>(abs((_e406 + ((_e407 - _e408) / ((6f * _e404) + 0.000001f)))), (_e404 / (_e415 + 0.000001f)), _e418);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4868_: bool;
let _e365 = given.uCalm;
let _e366 = (_e365 <= 0f);
phi_4868_ = _e366;
if _e366 {
let _e368 = given.uPull;
phi_4868_ = (_e368 <= 0f);
}
let _e371 = phi_4868_;
if _e371 {
let _e372 = (*c_2);
return _e372;
}
let _e373 = (*c_2);
param = _e373;
let _e374 = gradeToHsv_f((&param));
h = _e374;
let _e376 = given.uArcMid;
let _e378 = given.uArcWide;
let _e380 = h[0u];
let _e388 = h[1u];
let _e391 = h[2u];
param_1 = vec3<f32>(fract((_e376 + (_e378 * sin((6.2831855f * (_e380 - 0.32f)))))), (_e388 * 0.9f), _e391);
let _e393 = gradeToRgb_f((&param_1));
let _e394 = (*c_2);
let _e396 = given.uPull;
(*c_2) = mix(_e394, _e393, vec3(_e396));
let _e399 = (*c_2);
let _e401 = (*c_2);
(*c_2) = mix(_e401, vec3(dot(_e399, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e365));
let _e405 = min(_e365, 0.5f);
let _e406 = (*c_2);
return ((_e406 * (1f - (0.2f * _e405))) + vec3((0.024f * _e405)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e362 = (*turn);
let _e363 = (_e362 * 6.2831855f);
let _e364 = cos(_e363);
let _e365 = (*c_3);
let _e367 = (*c_3);
let _e372 = (*c_3);
return (((_e365 * _e364) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e367) * sin(_e363))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e372)) * (1f - _e364)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e361 = (*c_4);
return dot(_e361, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5185_: f32;
var phi_5186_: vec3<f32>;
var phi_5187_: f32;
let _e365 = (*c_5);
let _e369 = given.uTouch[0u];
(*c_5) = (min(_e365, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e369)));
let _e373 = (*c_5);
let _e376 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e373, vec3((1f + (select(1.1f, 0.7f, (_e376 < 0f)) * _e376)))), vec3<f32>(0f, 0f, 0f));
let _e384 = (*c_5);
param_2 = _e384;
let _e385 = worldLight_f((&param_2));
let _e388 = given.uTouch[3u];
phi_5185_ = _e385;
if (_e388 > 0f) {
let _e390 = (*c_5);
(*c_5) = max((_e390 + vec3((_e388 * (1f - (2f * min(_e385, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e398 = (*c_5);
param_3 = _e398;
let _e399 = worldLight_f((&param_3));
phi_5185_ = _e399;
}
let _e401 = phi_5185_;
let _e403 = given.uToned;
if (_e403 > 0f) {
let _e405 = clamp(_e401, 0f, 1f);
if (_e405 < 0.5f) {
let _e409 = given.uTones[0i];
let _e412 = given.uTones[1i];
phi_5186_ = mix(_e409, _e412, vec3(smoothstep(0f, 0.5f, _e405)));
} else {
let _e418 = given.uTones[1i];
let _e421 = given.uTones[2i];
phi_5186_ = mix(_e418, _e421, vec3(smoothstep(0.5f, 1f, _e405)));
}
let _e426 = phi_5186_;
let _e427 = (*c_5);
(*c_5) = mix(_e427, _e426, vec3(_e403));
}
let _e430 = (*c_5);
param_4 = _e430;
let _e431 = worldLight_f((&param_4));
let _e433 = (*c_5);
let _e436 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e431), _e433, vec3((1f + (select(1.2f, 1f, (_e436 < 0f)) * _e436)))), vec3<f32>(0f, 0f, 0f));
let _e446 = given.uMist[3u];
if (_e446 > 0f) {
let _e449 = (*p_1)[1u];
let _e451 = clamp((0.5f + _e449), 0f, 1f);
let _e453 = given.uMistFrom;
if (_e453 < 0f) {
phi_5187_ = mix(1f, (1f - _e451), -(_e453));
} else {
phi_5187_ = mix(1f, _e451, _e453);
}
let _e460 = phi_5187_;
let _e461 = (*c_5);
let _e463 = given.uMist;
(*c_5) = mix(_e461, _e463.xyz, vec3(clamp((_e446 * mix(1f, (1.4f * _e460), abs(_e453))), 0f, 1f)));
}
let _e472 = (*c_5);
let _e474 = given.uEdge;
let _e475 = (*p_1);
return (_e472 * (1f - (_e474 * smoothstep(0.3f, 1.05f, length((_e475 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e361 = (*light);
(*light) = max(_e361, vec3<f32>(0f, 0f, 0f));
let _e363 = (*light);
let _e364 = (*light);
let _e368 = (*light);
(*light) = ((_e363 * (vec3<f32>(1f, 1f, 1f) + (_e364 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e368));
let _e371 = (*light);
return pow(_e371, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn fDrawn_f(hue: ptr<function, vec3<f32>>, in: ptr<function, f32>, f: ptr<function, f32>, z: ptr<function, f32>, lit: ptr<function, f32>, loud: ptr<function, f32>, fine: ptr<function, f32>) -> vec3<f32> {
let _e367 = (*f);
let _e374 = (*z);
let _e377 = (*fine);
let _e379 = (*hue);
let _e381 = (*loud);
let _e384 = (*z);
let _e389 = (*lit);
let _e393 = (*in);
return mix((mix(vec3<f32>(0.86f, 0.82f, 0.74f), (_e379 * 1.2f), vec3(((0.25f + (0.6f * _e381)) * mix(0.9f, 0.35f, _e384)))) * (0.55f + (0.45f * _e389))), vec3<f32>(0.03f, 0.03f, 0.045f), vec3(max((0.8f * smoothstep(1.6f, 0.6f, _e393)), (0.45f * ((smoothstep(0.35f, 0f, abs((fract(((_e367 * 3.5f) + 0.5f)) - 0.5f))) * smoothstep(1f, 0.25f, _e374)) * _e377)))));
}
fn fRing_f(r_1: ptr<function, f32>, a: ptr<function, f32>, n: ptr<function, f32>, round_: ptr<function, f32>, point: ptr<function, f32>, vary: ptr<function, f32>) -> vec4<f32> {
var phi_5042_: f32;
let _e366 = fTwist;
let _e367 = (*r_1);
let _e371 = (*r_1);
let _e374 = (*a);
(*a) = (_e374 + ((_e366 * ((1.3f * _e367) - 0.45f)) * smoothstep(0f, 0.2f, _e371)));
let _e376 = (*point);
let _e377 = fNarrow;
let _e379 = fBroad;
(*point) = mix(mix(_e376, 1f, _e377), 0f, _e379);
let _e381 = fBroad;
let _e384 = (*round_);
(*round_) = (_e384 * (1f + (0.5f * _e381)));
let _e386 = (*a);
let _e387 = floor(_e386);
let _e388 = (*n);
let _e394 = (*n);
let _e399 = fract((sin((((_e387 - (floor((_e387 / _e388)) * _e388)) * 12.9898f) + (_e394 * 3.1f))) * 43758.547f));
let _e400 = (*a);
let _e406 = (*vary);
let _e408 = ((((_e400 - _e387) - 0.5f) * 2f) + (((_e399 - 0.5f) * 0.5f) * _e406));
let _e409 = (*vary);
let _e413 = (*r_1);
(*r_1) = (_e413 / (1f - ((0.28f * _e409) * _e399)));
let _e415 = fBroad;
if (_e415 > 0f) {
let _e417 = fBroad;
let _e426 = (*r_1);
(*r_1) = (_e426 * (1f + (_e417 * ((0.16f * exp(((-(_e408) * _e408) * 9f))) - 0.04f))));
}
let _e428 = fFrill;
if (_e428 > 0f) {
let _e430 = fFrill;
let _e443 = (*r_1);
let _e447 = (*r_1);
(*r_1) = (_e447 * (1f + ((_e430 * ((0.07f * sin(((_e408 * 8f) + (_e399 * 20f)))) + (0.05f * sin(((_e408 * 19f) + (_e399 * 50f)))))) * smoothstep(0.5f, 1f, _e443))));
}
let _e449 = (*round_);
let _e450 = (*r_1);
let _e451 = (*r_1);
let _e457 = (*r_1);
let _e460 = (*point);
let _e463 = (*point);
let _e466 = (*vary);
let _e470 = (*r_1);
let _e471 = (*point);
let _e477 = fNarrow;
let _e480 = (((min(1f, mix((_e449 * sqrt(max((1f - (_e450 * _e451)), 0f))), (2.2f * (1f - _e457)), _e460)) * ((0.93f - (0.25f * _e463)) - (0.2f * _e466))) * smoothstep(0f, 0.3f, (_e470 + (0.3f * (1f - _e471))))) * (1f - (0.35f * _e477)));
let _e481 = fFrill;
phi_5042_ = _e480;
if (_e481 > 0f) {
let _e483 = fFrill;
let _e485 = (*r_1);
phi_5042_ = (_e480 * (1f + (((_e483 * 0.13f) * sin(((_e485 * 24f) + (_e399 * 20f)))) * sign(_e408))));
}
let _e496 = phi_5042_;
let _e499 = (*r_1);
let _e503 = (*n);
let _e505 = (*r_1);
let _e511 = (*r_1);
return vec4<f32>(min(((((_e496 - abs(_e408)) * (_e499 + 0.05f)) * 3.1415927f) / _e503), (1f - _e505)), clamp((_e408 / max(_e496, 0.08f)), -1f, 1f), min(_e511, 1f), _e399);
}
fn fRow_f(ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>, th: ptr<function, f32>, far: ptr<function, f32>, L: ptr<function, f32>, n_1: ptr<function, f32>, turn_1: ptr<function, f32>, base: ptr<function, vec3<f32>>, lv: ptr<function, f32>, flare: ptr<function, f32>, px: ptr<function, f32>, edge: ptr<function, f32>) -> vec4<f32> {
var h_1: vec3<f32>;
var e: vec4<f32>;
var param_5: f32;
var param_6: f32;
var param_7: f32;
var param_8: f32;
var param_9: f32;
var param_10: f32;
var u: vec2<f32>;
var param_11: vec3<f32>;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var phi_5129_: f32;
var phi_5130_: f32;
var phi_5132_: f32;
var phi_5131_: f32;
var phi_5133_: vec3<f32>;
var phi_5134_: vec3<f32>;
var phi_5135_: vec3<f32>;
var phi_5140_: f32;
var phi_5139_: vec3<f32>;
let _e388 = (*th);
let _e389 = tan(_e388);
let _e390 = (_e389 * _e389);
let _e392 = (*rd)[1u];
let _e393 = (*rd)[1u];
let _e395 = (*rd);
let _e397 = (*rd);
let _e401 = ((_e392 * _e393) - (_e390 * dot(_e395.xz, _e397.xz)));
let _e403 = (*ro)[1u];
let _e404 = (*rd)[1u];
let _e406 = (*ro);
let _e408 = (*rd);
let _e412 = ((_e403 * _e404) - (_e390 * dot(_e406.xz, _e408.xz)));
let _e413 = (*ro)[1u];
let _e414 = (*ro)[1u];
let _e416 = (*ro);
let _e418 = (*ro);
let _e425 = ((_e412 * _e412) - (_e401 * ((_e413 * _e414) - (_e390 * dot(_e416.xz, _e418.xz)))));
let _e427 = sqrt(max(_e425, 0f));
let _e430 = select(_e401, 0.0001f, (abs(_e401) < 0.0001f));
let _e431 = -(_e412);
let _e433 = ((_e431 - _e427) / _e430);
let _e435 = ((_e431 + _e427) / _e430);
let _e436 = min(_e433, _e435);
let _e437 = max(_e433, _e435);
let _e439 = (*ro)[1u];
let _e440 = (*rd)[1u];
let _e444 = (step(0f, _e436) * step(0f, (_e439 + (_e436 * _e440))));
let _e446 = (*ro)[1u];
let _e447 = (*rd)[1u];
let _e451 = (step(0f, _e437) * step(0f, (_e446 + (_e437 * _e447))));
let _e452 = (*far);
if (_e452 > 0.5f) {
phi_5129_ = mix(_e436, _e437, _e451);
} else {
phi_5129_ = _e436;
}
let _e456 = phi_5129_;
let _e458 = (*far);
if (_e458 > 0.5f) {
phi_5130_ = max(_e444, _e451);
} else {
phi_5130_ = (_e444 * _e451);
}
let _e463 = phi_5130_;
let _e464 = (step(0f, _e425) * _e463);
let _e465 = (*ro);
let _e466 = (*rd);
let _e468 = (_e465 + (_e466 * _e456));
h_1 = _e468;
let _e470 = (*L);
let _e473 = h_1[2u];
let _e475 = h_1[0u];
let _e478 = (*n_1);
let _e480 = (*turn_1);
param_5 = (length(_e468) / _e470);
param_6 = (((atan2(_e473, _e475) * 0.15915494f) * _e478) + _e480);
let _e482 = (*n_1);
param_7 = _e482;
param_8 = 1.3f;
param_9 = 0.42f;
param_10 = 0.35f;
let _e483 = fRing_f((&param_5), (&param_6), (&param_7), (&param_8), (&param_9), (&param_10));
e = _e483;
let _e485 = e[0u];
let _e486 = (*L);
(*edge) = (((_e485 * _e486) * _e464) - (1f - _e464));
let _e491 = (*px);
let _e493 = ((_e491 * _e456) * 0.7f);
let _e494 = fLow;
phi_5132_ = 1f;
phi_5131_ = _e493;
if (_e494 > 0f) {
let _e496 = (*th);
let _e502 = (normalize((_e468.xz + vec2<f32>(0.00001f, 0.00001f))) * -(sin(_e496)));
let _e503 = (*th);
let _e509 = (*rd);
let _e511 = abs(dot(vec3<f32>(_e502.x, _e502.y, cos(_e503)).xzy, _e509));
let _e513 = fLow;
let _e517 = fLow;
phi_5132_ = mix(1f, smoothstep(0.02f, 0.2f, _e511), _e517);
phi_5131_ = (_e493 / mix(1f, max(_e511, 0.12f), _e513));
}
let _e520 = phi_5132_;
let _e522 = phi_5131_;
let _e524 = e[0u];
let _e525 = (*L);
let _e529 = ((smoothstep(-(_e522), _e522, (_e524 * _e525)) * _e464) * _e520);
let _e530 = _e468.xz;
u = (_e530 / vec2(max(length(_e530), 0.0001f)));
let _e535 = (*th);
let _e536 = sin(_e535);
let _e537 = (*th);
let _e538 = cos(_e537);
let _e539 = -(_e536);
let _e541 = u[0u];
let _e544 = u[1u];
let _e547 = u[1u];
let _e549 = u[0u];
let _e552 = e[1u];
let _e556 = u[0u];
let _e558 = u[1u];
let _e562 = e[2u];
let _e567 = normalize(((vec3<f32>((_e539 * _e541), _e538, (_e539 * _e544)) - ((vec3<f32>(-(_e547), 0f, _e549) * _e552) * 0.55f)) + ((vec3<f32>((_e538 * _e556), _e536, (_e538 * _e558)) * (_e562 - 0.55f)) * 0.7f)));
let _e568 = (*rd);
let _e570 = step(0f, dot(_e567, _e568));
let _e574 = fDay;
let _e578 = dot((_e567 * (1f - (2f * _e570))), normalize(mix(vec3<f32>(-0.49927658f, 0.39942124f, 0.7688859f), vec3<f32>(-0.35f, 0.9f, -0.2f), vec3(_e574))));
let _e579 = clamp(_e578, 0f, 1f);
let _e581 = clamp(-(_e578), 0f, 1f);
let _e582 = e[1u];
let _e583 = e[1u];
let _e588 = (1f - (0.35f / (1f + ((_e582 * _e583) * 30f))));
let _e589 = (*base);
let _e590 = e[2u];
let _e594 = e[2u];
let _e598 = (((_e589 * mix(0.1f, 1f, smoothstep(0.15f, 1f, _e590))) + (vec3<f32>(0.1f, 0.07f, 0.05f) * smoothstep(0.75f, 1f, _e594))) * _e588);
let _e600 = e[2u];
let _e605 = mix(_e598, (_e598 * vec3<f32>(0.55f, 0.8f, 0.5f)), vec3(((_e570 * (1f - _e600)) * 0.8f)));
let _e607 = given.uLevel;
let _e610 = (vec3<f32>(1f, 0.72f, 0.45f) * (0.7f + (0.3f * _e607)));
let _e615 = (*base);
let _e619 = (*lv);
let _e623 = e[2u];
let _e628 = (*base);
let _e629 = (*base);
let _e631 = (*lv);
let _e634 = e[2u];
let _e636 = e[2u];
let _e639 = (*base);
let _e642 = (*L);
let _e644 = e[0u];
let _e645 = (*L);
let _e651 = (*lv);
let _e656 = (*base);
let _e658 = (*flare);
let _e660 = e[2u];
let _e664 = (((((_e605 * (vec3<f32>(0.03f, 0.05f, 0.1f) + ((_e610 * _e579) * 0.62f))) + (((((_e605 * _e615) * _e610) * _e581) * (1f + (1.2f * _e619))) * (0.35f + (0.65f * _e623)))) + (((((_e628 * _e629) * _e631) * 0.22f) * _e634) * _e636)) + ((((_e639 + vec3<f32>(0.12f, 0.12f, 0.12f)) * _e610) * smoothstep((0.03f * _e642), 0f, (_e644 * _e645))) * ((0.1f + (0.25f * _e581)) + (0.3f * _e651)))) + (((_e656 + vec3<f32>(0.3f, 0.2f, 0.1f)) * _e658) * (0.3f + (0.7f * _e660))));
let _e665 = fDay;
phi_5133_ = _e664;
if (_e665 > 0f) {
let _e667 = (*base);
let _e668 = e[2u];
let _e671 = e[2u];
let _e681 = (*lv);
let _e685 = fDay;
phi_5133_ = mix(_e664, (((((_e667 * mix(0.5f, 1f, _e668)) + vec3((0.04f * _e671))) * _e588) * (vec3<f32>(0.3f, 0.33f, 0.37f) + (vec3<f32>(1.05f, 1f, 0.92f) * (_e579 + (0.35f * _e581))))) * (0.9f + (0.5f * _e681))), vec3(_e685));
}
let _e689 = phi_5133_;
let _e690 = fNight;
phi_5134_ = _e689;
if (_e690 > 0f) {
let _e692 = (*base);
let _e693 = (*lv);
let _e696 = (*lv);
let _e698 = e[2u];
let _e700 = e[2u];
let _e704 = (*base);
let _e706 = (*L);
let _e708 = e[0u];
let _e709 = (*L);
let _e713 = (*lv);
let _e721 = (*base);
let _e722 = (*flare);
let _e725 = fNight;
phi_5134_ = mix(_e689, ((((_e692 * ((0.03f + (0.25f * _e693)) + (((0.9f * _e696) * _e698) * _e700))) + (((_e704 + vec3<f32>(0.05f, 0.05f, 0.05f)) * smoothstep((0.05f * _e706), 0f, (_e708 * _e709))) * (0.1f + (0.5f * _e713)))) + ((_e605 * vec3<f32>(0.02f, 0.04f, 0.09f)) * _e579)) + (_e721 * _e722)), vec3(_e725));
}
let _e729 = phi_5134_;
let _e730 = fInk;
phi_5135_ = _e729;
if (_e730 > 0f) {
let _e732 = e[0u];
let _e733 = (*L);
let _e735 = (*px);
let _e742 = (*base);
param_11 = _e742;
param_12 = ((_e732 * _e733) / max(((_e735 * _e456) * 1.3f), 0.0035f));
let _e743 = e[1u];
param_13 = _e743;
let _e744 = e[2u];
param_14 = _e744;
param_15 = (_e579 + (0.5f * _e581));
let _e745 = (*lv);
param_16 = _e745;
param_17 = 1f;
let _e746 = fDrawn_f((&param_11), (&param_12), (&param_13), (&param_14), (&param_15), (&param_16), (&param_17));
let _e747 = (*base);
let _e748 = (*flare);
let _e751 = fInk;
phi_5135_ = mix(_e729, (_e746 + (_e747 * _e748)), vec3(_e751));
}
let _e755 = phi_5135_;
let _e756 = fGlass;
phi_5140_ = _e529;
phi_5139_ = _e755;
if (_e756 > 0f) {
let _e758 = (*base);
let _e760 = e[0u];
let _e763 = (*L);
let _e769 = e[1u];
let _e777 = e[2u];
let _e781 = (*flare);
let _e784 = (*lv);
let _e789 = fGlass;
let _e792 = fGlass;
let _e793 = e[0u];
let _e796 = (*L);
phi_5140_ = (_e529 * (1f - (_e792 * (0.62f - (0.4f * exp(((-(max(_e793, 0f)) * _e796) * 60f)))))));
phi_5139_ = mix(_e755, ((((_e758 + vec3<f32>(0.03f, 0.03f, 0.03f)) * (((0.1f + (0.9f * exp(((-(max(_e760, 0f)) * _e763) * 60f)))) + ((0.3f * smoothstep(0.4f, 0f, abs((fract(((_e769 * 3.5f) + 0.5f)) - 0.5f)))) * (1f - _e777))) + _e781)) * (0.5f + (1.5f * _e784))) * 1.6f), vec3(_e789));
}
let _e806 = phi_5140_;
let _e808 = phi_5139_;
return vec4<f32>(_e808.x, _e808.y, _e808.z, _e806);
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e361 = (*a_1);
let _e362 = cos(_e361);
let _e363 = (*a_1);
let _e364 = sin(_e363);
return mat2x2<f32>(vec2<f32>(_e362, -(_e364)), vec2<f32>(_e364, _e362));
}
fn fBokeh_f(p_2: ptr<function, vec2<f32>>, n_2: ptr<function, f32>, seed: ptr<function, f32>) -> vec3<f32> {
var param_18: vec2<f32>;
var phi_5125_: f32;
var phi_5126_: f32;
var phi_5127_: f32;
var phi_5128_: f32;
let _e364 = (*p_2);
let _e365 = (*n_2);
let _e367 = (*seed);
let _e370 = ((_e364 * _e365) + vec2((_e367 * 7.7f)));
let _e374 = (*seed);
param_18 = (floor(_e370) + vec2(_e374));
let _e377 = hash21_f((&param_18));
let _e379 = fract((_e377 * 57.31f));
let _e383 = floor((fract((_e377 * 131.7f)) * 4.99f));
if (_e383 < 0.5f) {
let _e386 = given.uDrone;
phi_5128_ = _e386;
} else {
if (_e383 < 1.5f) {
let _e389 = given.uPad;
phi_5127_ = _e389;
} else {
if (_e383 < 2.5f) {
let _e392 = given.uTexture;
phi_5126_ = _e392;
} else {
if (_e383 < 3.5f) {
let _e395 = given.uPhrase;
phi_5125_ = _e395;
} else {
let _e397 = given.uHits;
phi_5125_ = _e397;
}
let _e399 = phi_5125_;
phi_5126_ = _e399;
}
let _e401 = phi_5126_;
phi_5127_ = _e401;
}
let _e403 = phi_5127_;
phi_5128_ = _e403;
}
let _e405 = phi_5128_;
let _e410 = given.uTime;
let _e423 = length(((fract(_e370) - vec2<f32>(0.5f, 0.5f)) - (((vec2<f32>(_e377, _e379) - vec2<f32>(0.5f, 0.5f)) * 0.4f) + (vec2<f32>(sin(((_e410 * 0.11f) + (_e377 * 30f))), cos(((_e410 * 0.09f) + (_e379 * 30f)))) * 0.05f))));
let _e427 = (0.12f + (0.12f * fract((_e377 * 717.3f))));
let _e439 = given.uKind[i32(_e383)];
return ((((_e439 * _e439) * (smoothstep(_e427, (_e427 * 0.7f), _e423) * (0.55f + (0.45f * smoothstep((_e427 * 0.4f), (_e427 * 0.95f), _e423))))) * (0.004f + (0.06f * _e405))) * step(0.4f, _e379));
}
fn noise_f(p_3: ptr<function, vec2<f32>>) -> f32 {
var f_1: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
let _e366 = (*p_3);
let _e367 = floor(_e366);
let _e368 = (*p_3);
let _e369 = fract(_e368);
f_1 = ((_e369 * _e369) * (vec2<f32>(3f, 3f) - (_e369 * 2f)));
param_19 = _e367;
let _e374 = hash21_f((&param_19));
param_20 = (_e367 + vec2<f32>(1f, 0f));
let _e376 = hash21_f((&param_20));
let _e378 = f_1[0u];
param_21 = (_e367 + vec2<f32>(0f, 1f));
let _e381 = hash21_f((&param_21));
param_22 = (_e367 + vec2<f32>(1f, 1f));
let _e383 = hash21_f((&param_22));
let _e384 = f_1[0u];
let _e387 = f_1[1u];
return mix(mix(_e374, _e376, _e378), mix(_e381, _e383, _e384), _e387);
}
fn fBloom_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_23: vec2<f32>;
var param_24: vec2<f32>;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: vec2<f32>;
var param_29: f32;
var param_30: f32;
var ro_1: vec3<f32>;
var rd_1: vec3<f32>;
var rock: vec2<f32>;
var param_31: f32;
var param_32: f32;
var lv_1: array<f32, 5>;
var th_1: array<f32, 6>;
var c_6: vec4<f32>;
var param_33: vec3<f32>;
var param_34: vec3<f32>;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: vec3<f32>;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var nn: vec3<f32>;
var w: vec3<f32>;
var param_45: vec2<f32>;
var po: vec2<f32>;
var param_46: vec2<f32>;
var phi_5141_: vec3<f32>;
var phi_5142_: vec3<f32>;
var phi_5143_: vec3<f32>;
var phi_5144_: i32;
var phi_5170_: f32;
var phi_5171_: f32;
var phi_5148_: vec3<f32>;
var phi_5147_: f32;
var phi_5146_: f32;
var phi_5145_: i32;
var phi_5154_: i32;
var phi_5155_: i32;
var phi_5156_: f32;
var phi_5176_: vec3<f32>;
var phi_5174_: f32;
var local: f32;
var local_1: f32;
var local_2: vec3<f32>;
var local_3: f32;
var phi_5151_: vec3<f32>;
var local_4: i32;
var local_5: vec3<f32>;
var local_6: f32;
var local_7: f32;
let _e395 = given.uHits;
let _e397 = given.uCue;
let _e398 = max(_e395, _e397);
let _e400 = (*p_4)[1u];
let _e402 = (*p_4)[0u];
let _e408 = (*p_4);
let _e410 = length((_e408 - vec2<f32>(-0.85f, 0.5f)));
let _e416 = given.uLevel;
let _e419 = (mix(vec3<f32>(0.0004f, 0.004f, 0.003f), vec3<f32>(0.004f, 0.0015f, 0.008f), vec3(smoothstep(-0.5f, 0.5f, (_e400 + (0.3f * _e402))))) + ((vec3<f32>(0.1f, 0.03f, 0.008f) * exp((_e410 * -2.6f))) * (0.4f + _e416)));
let _e422 = given.uKind[0i];
let _e423 = (_e422 * _e422);
let _e424 = fDay;
phi_5141_ = _e419;
if (_e424 > 0f) {
let _e427 = (*p_4);
let _e433 = fDay;
phi_5141_ = mix(_e419, (mix(_e423, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.15f, 0.15f, 0.15f)) * (0.85f - (0.5f * length((_e427 - vec2<f32>(-0.4f, 0.35f)))))), vec3(_e433));
}
let _e437 = phi_5141_;
let _e438 = fNight;
phi_5142_ = _e437;
if (_e438 > 0f) {
let _e440 = fNight;
phi_5142_ = (_e437 * (1f - (0.7f * _e440)));
}
let _e445 = phi_5142_;
let _e446 = fPale;
phi_5143_ = _e445;
if (_e446 > 0f) {
let _e449 = fDay;
let _e454 = (*p_4);
let _e460 = (*p_4);
param_23 = (_e460 * 60f);
let _e462 = noise_f((&param_23));
let _e466 = fNight;
let _e469 = fPale;
phi_5143_ = mix(_e445, (((mix(vec3<f32>(1.5f, 1.44f, 1.32f), (_e423 * 1.6f), vec3((0.2f + (0.5f * _e449)))) * (1f - (0.35f * length((_e454 - vec2<f32>(-0.35f, 0.3f)))))) * (0.96f + (0.06f * _e462))) * mix(1f, 0.25f, _e466)), vec3(_e469));
}
let _e473 = phi_5143_;
let _e474 = fPale;
let _e476 = (*p_4);
param_24 = _e476;
param_25 = 2.6f;
param_26 = 1f;
let _e477 = fBokeh_f((&param_24), (&param_25), (&param_26));
let _e478 = (*p_4);
param_27 = 0.5f;
let _e479 = rot_f((&param_27));
param_28 = (_e478 * _e479);
param_29 = 4.3f;
param_30 = 2f;
let _e481 = fBokeh_f((&param_28), (&param_29), (&param_30));
let _e485 = (_e473 + ((_e477 + (_e481 * 0.7f)) * (1f - _e474)));
let _e486 = fDown;
let _e489 = fLow;
let _e493 = given.uTime;
let _e497 = (((0.64f + (0.8f * _e486)) - (0.5f * _e489)) + (0.02f * sin((_e493 * 0.09f))));
let _e500 = (0.3f * sin((_e493 * 0.045f)));
let _e503 = given.uOwn[1i];
let _e510 = cos(_e497);
let _e517 = (vec3<f32>((sin(_e500) * _e510), sin(_e497), (-(cos(_e500)) * _e510)) * (1.85f * (1f + (select(0.42f, 0.9f, (_e503 > 0f)) * _e503))));
ro_1 = _e517;
let _e518 = fRows;
let _e526 = normalize((vec3<f32>(0f, ((0.03f + (0.2f * _e518)) - (0.3f * max(_e503, 0f))), 0f) - _e517));
let _e528 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e526));
let _e529 = cross(_e526, _e528);
let _e531 = (*p_4)[0u];
let _e534 = (*p_4)[1u];
rd_1 = normalize((((_e526 * 1.55f) + (_e528 * _e531)) + (_e529 * _e534)));
let _e539 = given.uLow;
rock = (vec2<f32>(sin((_e493 * 0.31f)), sin(((_e493 * 0.23f) + 1f))) * (0.01f + (0.035f * _e539)));
let _e550 = rock[0u];
param_31 = _e550;
let _e551 = rot_f((&param_31));
let _e553 = rock[1u];
param_32 = _e553;
let _e554 = rot_f((&param_32));
let _e555 = ro_1;
let _e557 = (_e551 * _e555.xy);
ro_1[0u] = _e557.x;
ro_1[1u] = _e557.y;
let _e562 = rd_1;
let _e564 = (_e551 * _e562.xy);
rd_1[0u] = _e564.x;
rd_1[1u] = _e564.y;
let _e569 = ro_1;
let _e571 = (_e554 * _e569.zy);
ro_1[2u] = _e571.x;
ro_1[1u] = _e571.y;
let _e575 = rd_1;
let _e577 = (_e554 * _e575.zy);
rd_1[2u] = _e577.x;
rd_1[1u] = _e577.y;
let _e583 = given.uRes[1u];
let _e587 = given.uDrone;
let _e589 = given.uPad;
let _e591 = given.uTexture;
let _e593 = given.uPhrase;
lv_1 = array<f32, 5>(_e587, _e589, _e591, _e593, clamp((_e395 * 1.2f), 0f, 1f));
th_1[0i] = 0f;
phi_5144_ = 0i;
loop {
let _e599 = phi_5144_;
if (_e599 < 5i) {
let _e602 = lv_1[_e599];
let _e608 = (_e599 + 1i);
let _e610 = th_1[_e599];
local_4 = _e608;
if (_e599 == 0i) {
let _e612 = fRows;
phi_5171_ = (0.42f + (0.5f * _e612));
} else {
if (_e599 == 1i) {
let _e616 = fRows;
phi_5170_ = (0.17f + (0.1f * _e616));
} else {
phi_5170_ = 0.4f;
}
let _e620 = phi_5170_;
phi_5171_ = _e620;
}
let _e622 = phi_5171_;
let _e623 = fRows;
let _e628 = fClump;
let _e632 = th_1[_e599];
th_1[_e608] = (_e610 + (((mix(_e622, 0.115f, (clamp(((0.06f + (1.2f * _e602)) + (0.2f * _e416)), 0f, 1f) * (1f - (0.75f * _e623)))) * (1f - (0.7f * _e628))) * (1.42f - _e632)) * 0.70422536f));
continue;
} else {
break;
}
continuing {
let _e1022 = local_4;
phi_5144_ = _e1022;
}
}
let _e638 = fRows;
phi_5148_ = vec3<f32>(0f, 0f, 0f);
phi_5147_ = 1f;
phi_5146_ = 1f;
phi_5145_ = select(0i, -4i, (_e638 > 0f));
loop {
let _e642 = phi_5148_;
let _e644 = phi_5147_;
let _e646 = phi_5146_;
let _e648 = phi_5145_;
local = _e646;
local_1 = _e644;
local_2 = _e642;
local_3 = _e646;
if (_e648 < 12i) {
if (_e648 < 4i) {
phi_5154_ = (_e648 + 4i);
} else {
phi_5154_ = (11i - _e648);
}
let _e654 = phi_5154_;
let _e655 = (_e654 < 6i);
if _e655 {
phi_5155_ = (_e654 / 2i);
} else {
phi_5155_ = (_e654 - 3i);
}
let _e659 = phi_5155_;
let _e660 = f32(_e659);
if _e655 {
phi_5156_ = f32((1i - (_e654 & 1i)));
} else {
phi_5156_ = 0f;
}
let _e665 = phi_5156_;
let _e668 = th_1[(_e659 + 1i)];
let _e670 = th_1[_e659];
let _e679 = lv_1[_e659];
let _e691 = fNarrow;
let _e694 = fNarrow;
let _e699 = fBroad;
let _e705 = (0.5f * _e665);
let _e715 = given.uKind[_e659];
let _e718 = ((_e715 * _e715) * (vec3<f32>(0.9f, 0.9f, 0.9f) + _e715));
let _e721 = lv_1[_e659];
let _e734 = (((((1f - _e398) * 5.5f) - _e660) - 0.5f) + _e705);
let _e744 = ro_1;
param_33 = _e744;
let _e745 = rd_1;
param_34 = _e745;
param_35 = mix(_e668, (_e670 + (0.1f * step(_e660, 0.5f))), (_e665 * 0.42f));
param_36 = step(3.5f, f32(_e648));
param_37 = (((0.66f - (0.085f * _e660)) * (0.78f + (0.22f * clamp(((_e679 * 1.5f) + (0.3f * _e416)), 0f, 1f)))) * (1f + (0.07f * _e665)));
param_38 = max((((9f - _e660) + floor(((_e691 * 9f) - ((_e660 * 0.5f) * _e694)))) - floor((_e699 * 3.2f))), 3f);
param_39 = (((_e660 * 0.37f) + _e705) + (0.03f * sin(((_e493 * 0.13f) + (_e660 * 1.7f)))));
param_40 = (mix((mix(vec3<f32>(0.16f, 0.08f, 0.11f), _e718, vec3<f32>(0.5f, 0.5f, 0.5f)) * 0.4f), _e718, vec3(clamp((0.1f + (1.4f * _e721)), 0f, 1f))) * (1f - (0.22f * _e665)));
let _e746 = lv_1[_e659];
param_41 = _e746;
param_42 = ((sqrt(_e398) * exp(((-(_e734) * _e734) * 0.8f))) * 0.5f);
param_43 = (0.8387097f / _e583);
let _e747 = fRow_f((&param_33), (&param_34), (&param_35), (&param_36), (&param_37), (&param_38), (&param_39), (&param_40), (&param_41), (&param_42), (&param_43), (&param_44));
let _e748 = param_44;
c_6 = _e747;
let _e750 = c_6[3u];
let _e755 = (_e642 + ((_e747.xyz * (_e646 * _e750)) * _e644));
let _e756 = c_6[3u];
let _e758 = (_e646 * (1f - _e756));
let _e759 = fGlass;
let _e762 = fInk;
let _e763 = fDay;
let _e771 = (_e644 * (1f - (((0.55f * (1f - _e759)) * (1f - (0.35f * max(_e762, _e763)))) * smoothstep(-0.09f, 0.012f, _e748))));
local_6 = _e771;
phi_5176_ = _e755;
phi_5174_ = _e758;
if (_e648 == 3i) {
let _e773 = ro_1;
let _e774 = (_e773 - vec3<f32>(0f, 0.035f, 0f));
let _e775 = rd_1;
let _e776 = dot(_e774, _e775);
let _e780 = (((_e776 * _e776) - dot(_e774, _e774)) + 0.0055f);
let _e787 = normalize((_e774 + (_e775 * (-(_e776) - sqrt(max(_e780, 0f))))));
nn = _e787;
let _e788 = smoothstep(0f, 0.0008f, _e780);
let _e790 = nn[0u];
let _e795 = nn[2u];
phi_5176_ = (_e755 + ((((vec3<f32>(1f, 0.5f, 0.07f) * (_e758 * _e788)) * (0.65f + ((0.35f * sin((_e790 * 34f))) * sin((_e795 * 34f))))) * (((0.12f + (0.2f * _e416)) + (0.6f * _e398)) + ((0.5f + (0.6f * _e416)) * clamp((dot(_e787, vec3<f32>(-0.49927658f, 0.39942124f, 0.7688859f)) + 0.25f), 0f, 1f)))) * _e771));
phi_5174_ = (_e758 * (1f - _e788));
}
let _e820 = phi_5176_;
let _e822 = phi_5174_;
local_5 = _e820;
local_7 = _e822;
continue;
} else {
break;
}
continuing {
let _e1027 = local_5;
phi_5148_ = _e1027;
let _e1030 = local_6;
phi_5147_ = _e1030;
let _e1033 = local_7;
phi_5146_ = _e1033;
phi_5145_ = (_e648 + 1i);
}
}
let _e824 = ro_1;
let _e825 = -(_e824);
let _e832 = ((vec2<f32>(dot(_e825, _e528), dot(_e825, _e529)) * 1.55f) / vec2(dot(_e825, _e526)));
let _e833 = (vec3<f32>(0f, -1f, 0f) - _e824);
let _e841 = (((vec2<f32>(dot(_e833, _e528), dot(_e833, _e529)) * 1.55f) / vec2(dot(_e833, _e526))) - _e832);
let _e842 = (*p_4);
let _e847 = max((dot((_e842 - _e832), _e841) / dot(_e841, _e841)), 0f);
let _e848 = (*p_4);
let _e855 = (((_e848 - _e832) - (_e841 * _e847)).x + ((0.03f * _e847) * _e847));
let _e860 = fWater;
let _e863 = fDown;
let _e865 = (((smoothstep(0.022f, 0.018f, abs(_e855)) * step(0.001f, _e847)) * (1f - _e860)) * (1f - _e863));
let _e867 = local;
let _e869 = fInk;
let _e881 = local_1;
let _e884 = local_2;
let _e888 = local_3;
let _e890 = fWater;
phi_5151_ = _e485;
if (_e890 > 0f) {
let _e892 = ro_1;
let _e893 = rd_1;
let _e894 = ro_1[1u];
let _e897 = rd_1[1u];
let _e901 = (_e892 - ((_e893 * (_e894 + 0.02f)) / vec3(min(_e897, -0.02f))));
w = _e901;
let _e902 = _e901.xz;
let _e903 = length(_e902);
param_45 = ((_e902 * 4f) + vec2((_e493 * 0.1f)));
let _e917 = noise_f((&param_45));
let _e918 = (((sin(((_e903 * 26f) - (_e493 * 0.6f))) * exp((_e903 * -1.6f))) * 0.5f) + _e917);
let _e922 = given.uKind[1i];
let _e925 = given.uKind[2i];
let _e927 = w[0u];
let _e931 = mix(_e922, _e925, vec3(clamp((0.5f + _e927), 0f, 1f)));
let _e932 = fDay;
let _e956 = fWater;
let _e957 = rd_1[1u];
phi_5151_ = mix(_e485, ((((vec3<f32>(0.004f, 0.012f, 0.016f) + (_e423 * mix(0.12f, 0.8f, _e932))) * (1f + (0.7f * (_e918 - 0.5f)))) * (0.45f + (0.55f * smoothstep(0.2f, 0.9f, _e903)))) + ((((_e931 * _e931) * (0.04f + (0.22f * _e416))) * exp((((0.62f - _e903) * (_e903 - 0.62f)) * 9f))) * (_e918 + 0.5f))), vec3((_e956 * smoothstep(0f, -0.06f, _e957))));
}
let _e963 = phi_5151_;
let _e966 = (*p_4);
let _e968 = ((_e966 - _e832) - vec2<f32>(0f, 0.03f));
po = _e968;
let _e969 = length(_e968);
let _e971 = po[1u];
let _e973 = po[0u];
let _e974 = atan2(_e971, _e973);
let _e981 = vec2<f32>((_e974 * 7.321127f), ((_e969 * 16f) - ((1f - _e398) * 9f)));
param_46 = (floor(_e981) + vec2<f32>(3f, 3f));
let _e984 = hash21_f((&param_46));
let _e1010 = (*p_4);
let _e1011 = (*p_4);
return ((((_e963 * (_e888 * (1f - _e865))) + (_e884 + (((mix(vec3<f32>(0.03f, 0.08f, 0.03f), vec3<f32>(0.2f, 0.2f, 0.2f), vec3((0.5f * _e869))) * (_e867 * _e865)) * (vec3<f32>(0.25f, 0.25f, 0.25f) + (vec3<f32>(1f, 0.8f, 0.5f) * (1.4f * smoothstep(0.2f, -1f, (_e855 * 45.454544f)))))) * _e881))) + ((((((vec3<f32>(1f, 0.72f, 0.28f) * smoothstep(0.006f, 0.002f, length((((fract(_e981) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e984, fract((_e984 * 57.3f))) - vec2<f32>(0.5f, 0.5f)) * 0.6f)) * vec2<f32>((_e969 * 0.13659099f), 0.0625f))))) * step(0.8f, _e984)) * sqrt(_e398)) * smoothstep(0.03f, 0.1f, _e969)) * smoothstep(0.6f, 0.2f, _e969)) * 1.6f)) / vec3((1f + (0.95f * dot(_e1010, _e1011)))));
}
fn fLit_f(dir: ptr<function, vec2<f32>>, f_2: ptr<function, f32>, cup: ptr<function, f32>, lamp: ptr<function, vec3<f32>>) -> f32 {
let _e364 = (*dir);
let _e366 = (*cup);
let _e369 = (*dir)[1u];
let _e372 = (*dir)[0u];
let _e374 = (*f_2);
let _e377 = ((-(_e364) * _e366) + ((vec2<f32>(-(_e369), _e372) * _e374) * 0.7f));
let _e382 = (*lamp);
return clamp(dot(normalize(vec3<f32>(_e377.x, _e377.y, 1f)), _e382), 0f, 1f);
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_243_: bool;
var phi_250_: bool;
var phi_257_: bool;
let _e362 = (*uv)[0u];
let _e363 = (_e362 < 0f);
phi_243_ = _e363;
if !(_e363) {
let _e365 = (*uv)[0u];
phi_243_ = (_e365 > 1f);
}
let _e368 = phi_243_;
phi_250_ = _e368;
if !(_e368) {
let _e371 = (*uv)[1u];
phi_250_ = (_e371 < 0f);
}
let _e374 = phi_250_;
phi_257_ = _e374;
if !(_e374) {
let _e377 = (*uv)[1u];
phi_257_ = (_e377 > 1f);
}
let _e380 = phi_257_;
if _e380 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e381 = (*uv);
let _e382 = textureSample(uMapT, uMapS, _e381);
return _e382;
}
fn fMeadow_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_2: vec3<f32>;
var rd_2: vec3<f32>;
var sky: vec3<f32>;
var param_47: f32;
var param_48: vec2<f32>;
var l: vec2<f32>;
var c_7: vec2<f32>;
var dc: vec3<f32>;
var sc: vec2<f32>;
var m: vec4<f32>;
var param_49: vec2<f32>;
var param_50: vec2<f32>;
var param_51: vec2<f32>;
var lf: vec2<f32>;
var outer: vec4<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var inner: vec4<f32>;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var rim: vec2<f32>;
var param_64: vec2<f32>;
var param_65: f32;
var param_66: f32;
var param_67: vec3<f32>;
var param_68: vec2<f32>;
var param_69: f32;
var param_70: f32;
var param_71: vec3<f32>;
var param_72: vec2<f32>;
var param_73: f32;
var param_74: f32;
var param_75: vec3<f32>;
var param_76: vec3<f32>;
var param_77: f32;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: vec2<f32>;
var param_84: f32;
var param_85: f32;
var param_86: vec3<f32>;
var param_87: vec3<f32>;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: f32;
var param_95: vec2<f32>;
var lf_1: vec2<f32>;
var leaf: vec4<f32>;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: f32;
var param_102: vec2<f32>;
var param_103: vec2<f32>;
var param_104: f32;
var param_105: f32;
var param_106: vec3<f32>;
var param_107: vec2<f32>;
var param_108: vec2<f32>;
var param_109: vec2<f32>;
var param_110: vec2<f32>;
var param_111: vec2<f32>;
var param_112: vec2<f32>;
var phi_5043_: f32;
var phi_5045_: vec3<f32>;
var phi_5044_: vec3<f32>;
var phi_5046_: vec3<f32>;
var phi_5047_: vec3<f32>;
var phi_5048_: vec3<f32>;
var phi_5055_: vec3<f32>;
var phi_5077_: vec3<f32>;
var phi_5066_: f32;
var phi_5058_: f32;
var phi_5049_: i32;
var phi_5107_: vec3<f32>;
var phi_5105_: vec3<f32>;
var phi_5110_: vec3<f32>;
var phi_5109_: vec3<f32>;
var phi_5076_: vec3<f32>;
var phi_5065_: f32;
var phi_5057_: f32;
var phi_5050_: i32;
var phi_5083_: vec3<f32>;
var phi_5084_: vec3<f32>;
var phi_5051_: vec3<f32>;
var local_8: f32;
var local_9: f32;
var phi_5072_: f32;
var phi_5071_: vec3<f32>;
var local_10: f32;
var local_11: vec3<f32>;
var phi_5082_: vec3<f32>;
var local_12: vec3<f32>;
var local_13: f32;
var local_14: f32;
var local_15: vec3<f32>;
var local_16: vec3<f32>;
var local_17: f32;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
let _e443 = given.uRes[0u];
let _e446 = given.uRes[1u];
let _e448 = fDay;
let _e450 = (1f - (0.65f * _e448));
let _e453 = given.uOwn[1i];
if (_e453 == 0f) {
phi_5043_ = 1f;
} else {
phi_5043_ = exp2((-(_e453) * select(1.2f, 1f, (_e453 > 0f))));
}
let _e461 = phi_5043_;
let _e464 = given.uOwn[3i];
phi_5045_ = vec3<f32>(0f, 0.7899922f, 0.61311686f);
phi_5044_ = vec3<f32>(0f, -0.61311686f, 0.7899922f);
if (_e464 != 0f) {
let _e466 = fDown;
let _e469 = fLow;
let _e471 = ((0.66f + (0.8f * _e466)) - (0.5f * _e469));
let _e472 = sin(_e471);
let _e474 = cos(_e471);
phi_5045_ = vec3<f32>(0f, _e474, _e472);
phi_5044_ = vec3<f32>(0f, -(_e472), _e474);
}
let _e478 = phi_5045_;
let _e480 = phi_5044_;
let _e482 = given.uTime;
let _e486 = fDown;
let _e489 = fLow;
let _e495 = fLow;
let _e500 = given.uTravel;
let _e502 = vec3<f32>((0.25f * sin((_e482 * 0.05f))), (((2.3f + (0.5f * _e486)) - (0.85f * _e489)) + ((0.6f * max(-(_e453), 0f)) * (1f - _e495))), (_e500 * 0.045f));
ro_2 = _e502;
let _e505 = (*p_5)[0u];
let _e509 = (*p_5)[1u];
let _e512 = normalize((((_e480 * 1.15f) + vec3<f32>(_e505, 0f, 0f)) + (_e478 * _e509)));
rd_2 = _e512;
sky = _e512;
let _e514 = rd_2[1u];
rd_2[1u] = min(_e514, -0.03f);
let _e517 = given.uHits;
let _e519 = given.uCue;
let _e520 = max(_e517, _e519);
let _e521 = fDay;
let _e524 = fNight;
let _e526 = mix(mix(vec3<f32>(1f, 0.68f, 0.38f), vec3<f32>(1.3f, 1.22f, 1.1f), vec3(_e521)), vec3<f32>(0.07f, 0.11f, 0.2f), vec3(_e524));
let _e527 = fDay;
let _e530 = fNight;
let _e532 = mix(mix(vec3<f32>(0.045f, 0.075f, 0.15f), vec3<f32>(0.3f, 0.34f, 0.38f), vec3(_e527)), vec3<f32>(0.012f, 0.02f, 0.045f), vec3(_e530));
let _e533 = (1.3f / _e446);
let _e534 = (*p_5)[1u];
let _e536 = (*p_5)[0u];
let _e546 = mix(vec3<f32>(0.014f, 0.014f, 0.035f), vec3<f32>(0.55f, 0.2f, 0.09f), vec3((smoothstep(0.05f, 0.6f, _e534) * (0.55f + (0.45f * exp(-(pow(((_e536 + 0.35f) * 1.3f), 2f))))))));
let _e549 = given.uKind[0i];
let _e550 = (_e549 * _e549);
let _e551 = fDay;
phi_5046_ = _e546;
if (_e551 > 0f) {
let _e554 = (*p_5)[1u];
let _e559 = fDay;
phi_5046_ = mix(_e546, (mix(_e550, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.25f, 0.25f, 0.25f)) * (1.1f + (0.5f * smoothstep(0.5f, -0.1f, _e554)))), vec3(_e559));
}
let _e563 = phi_5046_;
let _e564 = fNight;
phi_5047_ = _e563;
if (_e564 > 0f) {
let _e568 = fNight;
phi_5047_ = mix(_e563, ((_e550 * 0.16f) + vec3<f32>(0.002f, 0.004f, 0.01f)), vec3(_e568));
}
let _e572 = phi_5047_;
let _e573 = fPale;
phi_5048_ = _e572;
if (_e573 > 0f) {
let _e580 = fPale;
phi_5048_ = mix(_e572, ((vec3<f32>(0.95f, 0.93f, 0.9f) * (_e532 + (_e526 * 0.55f))) + (_e572 * 0.3f)), vec3((0.6f * _e580)));
}
let _e585 = phi_5048_;
let _e586 = fLow;
phi_5055_ = _e585;
if (_e586 > 0f) {
let _e588 = (*p_5);
let _e590 = length((_e588 - vec2<f32>(-0.34f, 0.3f)));
let _e592 = sky[1u];
let _e593 = max(_e592, 0f);
let _e608 = fNight;
let _e615 = fLow;
phi_5055_ = mix(_e585, (((_e585 * (0.55f + (0.9f * exp((_e593 * -4f))))) + (((_e550 * 0.15f) + (_e526 * 0.5f)) * exp((_e590 * -5f)))) + (((_e526 + (_e550 * _e608)) * 1.6f) * smoothstep(0.085f, 0.081f, _e590))), vec3(_e615));
}
let _e619 = phi_5055_;
phi_5077_ = vec3<f32>(0f, 0f, 0f);
phi_5066_ = 1f;
phi_5058_ = 1f;
phi_5049_ = 0i;
loop {
let _e621 = phi_5077_;
let _e623 = phi_5066_;
let _e625 = phi_5058_;
let _e627 = phi_5049_;
local_15 = _e621;
local_17 = _e623;
local_19 = _e625;
if (_e627 < 4i) {
let _e629 = f32(_e627);
let _e640 = fWater;
let _e641 = mix(((0.86f - (0.17f * _e629)) * (1f - (0.5f * max(_e453, 0f)))), (0.12f - (0.02f * _e629)), _e640);
let _e642 = fRows;
let _e644 = (mix((0.72f - (0.05f * _e629)), 0.66f, _e642) * _e461);
let _e647 = fRows;
param_47 = ((0.4f + (_e629 * 1.13f)) * (1f - _e647));
let _e650 = rot_f((&param_47));
let _e656 = fRows;
let _e660 = ro_2[1u];
let _e662 = rd_2[1u];
let _e663 = ((_e641 - _e660) / _e662);
let _e665 = rd_2;
let _e668 = (_e502.xz + (_e665.xz * _e663));
let _e672 = (((_e650 * _e668) / vec2(_e644)) + mix(vec2((_e629 * 7.3f)), vec2<f32>((_e629 * 7f), (_e629 * 7.25f)), vec2(_e656)));
let _e673 = floor(_e672);
param_48 = (_e673 + vec2((_e629 * 31.7f)));
let _e677 = hash21_f((&param_48));
let _e679 = fract((_e677 * 57.31f));
let _e681 = fract((_e677 * 131.7f));
let _e683 = fract((_e677 * 717.3f));
let _e689 = fRows;
let _e694 = (((((_e672 - _e673) - vec2<f32>(0.5f, 0.5f)) - (((vec2<f32>(_e677, _e679) - vec2<f32>(0.5f, 0.5f)) * 0.16f) * (1f - _e689))) * _e650) * _e644);
let _e695 = (_e668 - _e694);
c_7 = _e695;
let _e697 = given.uLow;
let _e702 = c_7[0u];
let _e710 = c_7[1u];
let _e719 = (_e694 - (vec2<f32>(sin((((_e482 * 0.5f) + (_e702 * 0.7f)) + (_e677 * 3f))), (0.6f * sin((((_e482 * 0.37f) + (_e710 * 0.9f)) + (_e679 * 5f))))) * (0.012f + (0.05f * _e697))));
l = _e719;
let _e720 = c_7[0u];
let _e721 = c_7[1u];
let _e723 = (vec3<f32>(_e720, _e641, _e721) - _e502);
dc = _e723;
let _e725 = dc[0u];
sc = ((vec2<f32>(_e725, dot(_e723, _e478)) * 1.15f) / vec2(dot(_e723, _e480)));
let _e733 = sc[0u];
let _e738 = sc[1u];
param_49 = vec2<f32>((((_e733 / (_e443 / _e446)) * 0.96f) + 0.5f), (0.5f - (_e738 * 0.96f)));
let _e742 = piece_f((&param_49));
m = _e742;
let _e744 = m[3u];
let _e746 = given.uEnergy;
let _e750 = clamp((_e744 * (0.7f + (0.6f * _e746))), 0f, 1f);
let _e752 = ro_2[0u];
let _e755 = ro_2[2u];
let _e757 = fDown;
let _e765 = (length((_e695 - vec2<f32>((_e752 + 0.4f), ((_e755 + 3.6f) - (3.2f * _e757))))) - ((1f - _e520) * 3.8f));
let _e771 = (sqrt(_e520) * exp(((_e765 * -1.2f) * (_e765 * 1.2f))));
let _e776 = clamp(((0.08f + (1.15f * _e750)) + (0.9f * _e771)), 0f, 1f);
let _e778 = m[3u];
let _e781 = (_e742.xyz / vec3(max(_e778, 0.02f)));
let _e785 = m[3u];
let _e791 = given.uLevel;
param_50 = ((_e695 * 0.45f) + vec2<f32>((_e482 * 0.02f), 0f));
let _e798 = noise_f((&param_50));
let _e803 = (_e526 * (0.4f + smoothstep((0.5f - (0.35f * _e791)), 0.75f, (_e798 + (0.5f * _e771)))));
let _e806 = given.uKind[4i];
let _e820 = ((mix(mix(vec3<f32>(0.6f, 0.55f, 0.4f), mix(_e781, ((_e781 * _e781) * 1.5f), vec3<f32>(0.75f, 0.75f, 0.75f)), vec3(clamp((_e785 * 6f), 0f, 1f))), (((_e806 * _e806) * 1.8f) + vec3<f32>(0.25f, 0.08f, 0.1f)), vec3(clamp(((_e771 * 1.2f) - _e750), 0f, 1f))) * (0.7f + (0.6f * _e677))) + (vec3<f32>(0.12f, -0.03f, 0.1f) * (_e683 - 0.5f)));
let _e826 = fClump;
param_51 = ((_e695 * 0.55f) + vec2<f32>(3f, 3f));
let _e829 = noise_f((&param_51));
let _e833 = step((0.12f + (_e826 * smoothstep(0.42f, 0.6f, _e829))), _e681);
let _e841 = fLow;
let _e844 = ((((_e644 * 0.33f) * (0.75f + (0.25f * _e681))) * (0.34f + (0.66f * _e776))) * (1f - (0.16f * _e841)));
let _e846 = l[0u];
let _e848 = l[1u];
let _e849 = fDown;
let _e852 = fLow;
let _e858 = (vec2<f32>(_e846, (_e848 * ((0.8f + (0.2f * _e849)) - (0.2f * _e852)))) / vec2(_e844));
lf = _e858;
let _e860 = ((_e533 * _e663) * 0.86956525f);
let _e863 = max((2.5f - _e663), 0f);
let _e867 = ((_e860 / _e844) * (1f + ((5f * _e863) * _e863)));
let _e868 = fNarrow;
let _e871 = fBroad;
let _e874 = step(((0.68f - (0.69f * _e868)) + (0.33f * _e871)), _e679);
let _e876 = fBroad;
let _e885 = mix((5f + floor(((_e683 * 3.99f) * (1f - (0.8f * _e876))))), (11f + floor((_e683 * 2.99f))), _e874);
let _e886 = length(_e858);
let _e888 = lf[1u];
let _e890 = lf[0u];
let _e894 = (((atan2(_e888, _e890) * 0.15915494f) * _e885) + _e677);
let _e897 = (_e858 / vec2(max(_e886, 0.001f)));
let _e898 = mix(0.68f, 0.8f, _e874);
let _e899 = (0.3f * _e874);
param_52 = _e886;
param_53 = _e894;
param_54 = _e885;
param_55 = 1.5f;
param_56 = _e899;
param_57 = 0.5f;
let _e900 = fRing_f((&param_52), (&param_53), (&param_54), (&param_55), (&param_56), (&param_57));
outer = _e900;
let _e901 = (_e886 / _e898);
param_58 = _e901;
param_59 = (_e894 + 0.5f);
param_60 = _e885;
param_61 = 1.5f;
param_62 = _e899;
param_63 = 0.5f;
let _e903 = fRing_f((&param_58), (&param_59), (&param_60), (&param_61), (&param_62), (&param_63));
inner = _e903;
let _e905 = outer[0u];
let _e907 = inner[0u];
rim = vec2<f32>(_e905, (_e907 * _e898));
let _e910 = -(_e867);
let _e911 = outer[0u];
outer[0u] = smoothstep(_e910, _e867, _e911);
let _e913 = inner[0u];
inner[0u] = smoothstep(_e910, _e867, (_e913 * _e898));
let _e918 = (0.5f * _e776);
let _e921 = smoothstep((0.2f + _e867), (0.2f - _e867), (_e886 / (0.5f + _e918)));
let _e929 = ((((_e820 * _e820) * _e803) * clamp((0.15f - (dot(_e897, vec2<f32>(-0.53167427f, 0.53167427f)) * 1.2f)), 0f, 1f)) * 1.3f);
let _e931 = outer[2u];
let _e934 = outer[2u];
let _e936 = outer[2u];
let _e941 = outer[1u];
let _e942 = outer[1u];
let _e947 = outer[1u];
let _e948 = outer[1u];
let _e956 = (_e803 * 1.1f);
param_64 = _e897;
let _e958 = outer[1u];
param_65 = _e958;
param_66 = (0.9f - _e918);
param_67 = vec3<f32>(-0.53167427f, 0.53167427f, 0.65927607f);
let _e959 = fLit_f((&param_64), (&param_65), (&param_66), (&param_67));
let _e963 = outer[2u];
let _e969 = ((((((_e820 * mix(0.4f, 1f, _e931)) + vec3(((0.08f * _e934) * _e936))) * ((0.75f + (0.25f * (1f - (_e941 * _e942)))) * (1f - (0.3f / (1f + ((_e947 * _e948) * 60f)))))) * (_e532 + (_e956 * _e959))) + (_e929 * _e963)) * (1f - (0.5f * smoothstep(1.25f, 0.6f, _e901))));
let _e971 = inner[2u];
let _e974 = inner[2u];
let _e976 = inner[2u];
let _e981 = inner[1u];
let _e982 = inner[1u];
let _e987 = inner[1u];
let _e988 = inner[1u];
param_68 = _e897;
let _e998 = inner[1u];
param_69 = _e998;
param_70 = (1.3f - (0.6f * _e776));
param_71 = vec3<f32>(-0.53167427f, 0.53167427f, 0.65927607f);
let _e999 = fLit_f((&param_68), (&param_69), (&param_70), (&param_71));
let _e1003 = inner[2u];
let _e1005 = (((((_e820 * mix(0.5f, 1.15f, _e971)) + vec3(((0.12f * _e974) * _e976))) * ((0.75f + (0.25f * (1f - (_e981 * _e982)))) * (1f - (0.3f / (1f + ((_e987 * _e988) * 60f)))))) * (_e532 + (_e956 * _e999))) + (_e929 * _e1003));
let _e1006 = fInk;
phi_5107_ = _e1005;
phi_5105_ = _e969;
if (_e1006 > 0f) {
let _e1008 = smoothstep(0.1f, 0.03f, _e867);
let _e1010 = rim[0u];
let _e1011 = max(_e867, 0.02f);
param_72 = _e897;
let _e1013 = outer[1u];
param_73 = _e1013;
param_74 = 0.5f;
param_75 = vec3<f32>(-0.53167427f, 0.53167427f, 0.65927607f);
let _e1014 = fLit_f((&param_72), (&param_73), (&param_74), (&param_75));
param_76 = _e820;
param_77 = (_e1010 / _e1011);
let _e1015 = outer[1u];
param_78 = _e1015;
let _e1016 = outer[2u];
param_79 = _e1016;
param_80 = _e1014;
param_81 = _e750;
param_82 = _e1008;
let _e1017 = fDrawn_f((&param_76), (&param_77), (&param_78), (&param_79), (&param_80), (&param_81), (&param_82));
let _e1018 = fInk;
let _e1022 = rim[1u];
param_83 = _e897;
let _e1024 = inner[1u];
param_84 = _e1024;
param_85 = 0.9f;
param_86 = vec3<f32>(-0.53167427f, 0.53167427f, 0.65927607f);
let _e1025 = fLit_f((&param_83), (&param_84), (&param_85), (&param_86));
param_87 = _e820;
param_88 = (_e1022 / _e1011);
let _e1026 = inner[1u];
param_89 = _e1026;
let _e1027 = inner[2u];
param_90 = _e1027;
param_91 = _e1025;
param_92 = _e750;
param_93 = _e1008;
let _e1028 = fDrawn_f((&param_87), (&param_88), (&param_89), (&param_90), (&param_91), (&param_92), (&param_93));
let _e1029 = fInk;
phi_5107_ = mix(_e1005, _e1028, vec3(_e1029));
phi_5105_ = mix(_e969, _e1017, vec3(_e1018));
}
let _e1033 = phi_5107_;
let _e1035 = phi_5105_;
let _e1036 = fGlass;
phi_5110_ = _e1033;
phi_5109_ = _e1035;
if (_e1036 > 0f) {
let _e1039 = rim[0u];
let _e1040 = max(_e1039, 0f);
let _e1046 = outer[1u];
let _e1047 = outer[1u];
let _e1056 = fGlass;
let _e1060 = rim[1u];
let _e1061 = max(_e1060, 0f);
let _e1067 = inner[1u];
let _e1068 = inner[1u];
let _e1077 = fGlass;
phi_5110_ = mix(_e1033, ((_e820 * ((0.2f + (1.3f * exp((_e1061 * -22f)))) + (0.3f / (1f + ((_e1067 * _e1068) * 60f))))) * (0.5f + _e750)), vec3(_e1077));
phi_5109_ = mix(_e1035, ((_e820 * ((0.12f + (1.1f * exp((_e1040 * -22f)))) + (0.25f / (1f + ((_e1046 * _e1047) * 60f))))) * (0.4f + _e750)), vec3(_e1056));
}
let _e1081 = phi_5110_;
let _e1083 = phi_5109_;
let _e1084 = (_e820 * _e771);
let _e1085 = fNight;
let _e1086 = fDay;
let _e1089 = fPale;
let _e1093 = outer[2u];
let _e1096 = fNight;
let _e1097 = fDay;
let _e1100 = fPale;
let _e1105 = fNight;
let _e1110 = outer[2u];
let _e1112 = outer[2u];
let _e1117 = fNight;
let _e1122 = ((_e1081 + (_e1084 * ((_e1096 + (0.6f * _e1097)) + (0.3f * _e1100)))) + ((_e820 * _e1117) * (0.05f + (0.9f * _e750))));
let _e1124 = (_e532 + (_e803 * 0.7f));
let _e1125 = (vec3<f32>(0.04f, 0.09f, 0.03f) * _e1124);
let _e1127 = fInk;
let _e1128 = fGlass;
let _e1132 = (smoothstep(0.45f, 0.1f, _e776) * (1f - (0.6f * max(_e1127, _e1128))));
let _e1133 = outer[2u];
let _e1145 = (_e858 * 3f);
let _e1156 = lf[0u];
let _e1160 = lf[1u];
let _e1170 = inner[0u];
let _e1173 = (1f - _e1132);
let _e1183 = outer[0u];
let _e1184 = inner[0u];
let _e1188 = fGlass;
let _e1193 = ((max(max(_e1183, _e1184), _e921) * _e833) * (1f - ((_e1188 * 0.55f) * (1f - _e921))));
let _e1196 = vec3((1f - exp(((_e663 * -0.07f) * _e450))));
let _e1201 = (_e623 * (1f - _e1193));
let _e1202 = fGlass;
let _e1206 = fDay;
let _e1207 = fPale;
let _e1218 = (_e625 * (1f - ((((0.6f * (1f - (0.8f * _e1202))) * (1f - (0.4f * max(_e1206, _e1207)))) * _e833) * smoothstep(1.9f, 0.5f, length((_e858 - vec2<f32>(0.35f, -0.5f)))))));
let _e1219 = rd_2;
let _e1222 = rd_2[1u];
let _e1226 = ((-(_e1219.xz) / vec2(abs(_e1222))) * _e641);
let _e1230 = clamp((dot(_e719, _e1226) / dot(_e1226, _e1226)), 0f, 1f);
let _e1231 = (0.011f + _e860);
let _e1242 = fWater;
let _e1244 = ((((smoothstep(_e1231, (_e1231 * 0.4f), length((_e719 - (_e1226 * _e1230)))) * smoothstep(0.75f, 0.1f, _e1230)) * _e833) * step(0.001f, _e1230)) * (1f - _e1242));
let _e1246 = fInk;
local_12 = ((_e621 + (mix(((mix(mix(mix(((_e1083 + ((_e1084 * ((_e1085 + (0.6f * _e1086)) + (0.3f * _e1089))) * _e1093)) + (((_e820 * _e1105) * (0.05f + (0.75f * _e750))) * (0.3f + ((0.7f * _e1110) * _e1112)))), (_e1125 * (0.6f + (0.6f * _e1133))), vec3((_e1132 * 0.85f))), mix(_e1122, (_e1125 + (_e1122 * 0.5f)), vec3((_e1132 * 0.6f))), vec3(_e1170)), ((vec3<f32>(0.85f, 0.45f, 0.06f) * (_e532 + (_e803 * (0.25f + clamp(dot(normalize(vec3<f32>(_e1145.x, _e1145.y, 1f)), vec3<f32>(-0.53167427f, 0.53167427f, 0.65927607f)), 0f, 1f))))) * (0.8f + (((0.2f * sin((_e1156 * 60f))) * sin((_e1160 * 60f))) * clamp((1f - (_e867 * 8f)), 0f, 1f)))), vec3((_e921 * _e1173))) + (((((_e820 * _e803) * 0.3f) * _e750) * _e750) * _e1173)) * _e625), _e619, _e1196) * (_e623 * _e1193))) + (mix(((mix(vec3<f32>(0.03f, 0.075f, 0.025f), vec3<f32>(0.12f, 0.12f, 0.12f), vec3(_e1246)) * _e1124) * _e1218), _e619, _e1196) * (_e1201 * _e1244)));
local_13 = (_e1201 * (1f - _e1244));
local_14 = _e1218;
continue;
} else {
break;
}
continuing {
let _e1642 = local_12;
phi_5077_ = _e1642;
let _e1645 = local_13;
phi_5066_ = _e1645;
let _e1648 = local_14;
phi_5058_ = _e1648;
phi_5049_ = (_e627 + 1i);
}
}
let _e1656 = local_15;
phi_5076_ = _e1656;
let _e1661 = local_17;
phi_5065_ = _e1661;
let _e1666 = local_19;
phi_5057_ = _e1666;
phi_5050_ = 0i;
loop {
let _e1258 = phi_5076_;
let _e1260 = phi_5065_;
let _e1262 = phi_5057_;
let _e1264 = phi_5050_;
local_8 = _e1262;
local_9 = _e1262;
local_21 = _e1262;
local_10 = _e1260;
local_11 = _e1258;
if (_e1264 < 4i) {
let _e1266 = f32(_e1264);
let _e1277 = fWater;
let _e1279 = fRows;
let _e1281 = (mix((0.72f - (0.05f * _e1266)), 0.66f, _e1279) * _e461);
let _e1284 = fRows;
param_94 = ((0.4f + (_e1266 * 1.13f)) * (1f - _e1284));
let _e1287 = rot_f((&param_94));
let _e1293 = fRows;
let _e1298 = ro_2[1u];
let _e1300 = rd_2[1u];
let _e1301 = (((mix(((0.86f - (0.17f * _e1266)) * (1f - (0.5f * max(_e453, 0f)))), (0.12f - (0.02f * _e1266)), _e1277) * 0.3f) - _e1298) / _e1300);
let _e1302 = _e502.xz;
let _e1303 = rd_2;
let _e1310 = (((_e1287 * (_e1302 + (_e1303.xz * _e1301))) / vec2(_e1281)) + mix(vec2((_e1266 * 7.3f)), vec2<f32>((_e1266 * 7f), (_e1266 * 7.25f)), vec2(_e1293)));
let _e1311 = floor(_e1310);
param_95 = (_e1311 + vec2((_e1266 * 31.7f)));
let _e1315 = hash21_f((&param_95));
let _e1317 = fract((_e1315 * 57.31f));
let _e1319 = fract((_e1315 * 131.7f));
let _e1330 = (0.7f + (0.3f * fract((_e1315 * 717.3f))));
let _e1333 = (((((_e1310 - _e1311) - vec2<f32>(0.5f, 0.5f)) - ((vec2<f32>(_e1315, _e1317) - vec2<f32>(0.5f, 0.5f)) * 0.16f)) * _e1287) / vec2((0.42f * _e1330)));
lf_1 = _e1333;
let _e1337 = (((_e533 * _e1301) * 0.86956525f) / (_e1281 * 0.36f));
let _e1338 = length(_e1333);
let _e1341 = (4f + floor((_e1319 * 3.99f)));
let _e1343 = lf_1[1u];
let _e1345 = lf_1[0u];
param_96 = _e1338;
param_97 = (((atan2(_e1343, _e1345) * 0.15915494f) * _e1341) + _e1317);
param_98 = _e1341;
param_99 = 1f;
param_100 = 1f;
param_101 = 1f;
let _e1350 = fRing_f((&param_96), (&param_97), (&param_98), (&param_99), (&param_100), (&param_101));
leaf = _e1350;
let _e1351 = rd_2;
let _e1354 = (_e1302 + (_e1351.xz * _e1301));
let _e1356 = given.uLevel;
param_102 = ((_e1354 * 0.45f) + vec2<f32>((_e482 * 0.02f), 0f));
let _e1363 = noise_f((&param_102));
let _e1368 = leaf[2u];
let _e1374 = leaf[3u];
let _e1379 = leaf[1u];
let _e1380 = leaf[1u];
let _e1386 = ((mix(vec3<f32>(0.01f, 0.04f, 0.018f), vec3<f32>(0.035f, 0.1f, 0.03f), vec3(_e1368)) * ((0.6f + (0.6f * _e1315)) + (0.4f * _e1374))) * (1f + (0.6f / (1f + ((_e1379 * _e1380) * 30f)))));
let _e1387 = fInk;
phi_5083_ = _e1386;
if (_e1387 > 0f) {
let _e1390 = leaf[0u];
let _e1393 = leaf[1u];
let _e1394 = leaf[1u];
let _e1402 = fInk;
phi_5083_ = mix(_e1386, mix(vec3<f32>(0.5f, 0.52f, 0.46f), vec3<f32>(0.06f, 0.06f, 0.06f), vec3(max((0.7f * smoothstep(0.06f, 0.01f, _e1390)), (0.5f / (1f + ((_e1393 * _e1394) * 60f)))))), vec3(_e1402));
}
let _e1406 = phi_5083_;
let _e1410 = fWater;
phi_5084_ = _e1406;
if (_e1410 > 0f) {
let _e1413 = lf_1[0u];
let _e1416 = lf_1[1u];
let _e1417 = (_e1317 - 0.5f);
let _e1429 = leaf;
let _e1431 = fWater;
leaf = mix(_e1429, vec4<f32>(min((0.95f - _e1338), (((abs(((_e1413 * (_e1315 - 0.5f)) + (_e1416 * _e1417))) * 2.5f) + step(0f, dot(_e1333, vec2<f32>(_e1417, (0.5f - _e1315))))) - 0.02f)), 0.5f, _e1338, 0.5f), vec4(_e1431));
let _e1440 = fWater;
phi_5084_ = mix(_e1406, ((vec3<f32>(0.06f, 0.15f, 0.08f) * (0.6f + (0.8f * _e1315))) * (0.8f + (0.5f * _e1338))), vec3(_e1440));
}
let _e1444 = phi_5084_;
param_103 = (_e1333 / vec2(max(_e1338, 0.001f)));
let _e1448 = leaf[1u];
param_104 = _e1448;
param_105 = -0.5f;
param_106 = vec3<f32>(-0.53167427f, 0.53167427f, 0.65927607f);
let _e1449 = fLit_f((&param_103), (&param_104), (&param_105), (&param_106));
let _e1456 = leaf[0u];
let _e1458 = fWater;
let _e1461 = fClump;
param_107 = (((_e1354 - ((_e1333 * 0.42f) * _e1330)) * 0.55f) + vec2<f32>(3f, 3f));
let _e1464 = noise_f((&param_107));
let _e1470 = fGlass;
let _e1473 = ((smoothstep(-(_e1337), _e1337, _e1456) * step(((0.12f + (0.25f * _e1458)) + (_e1461 * smoothstep(0.42f, 0.6f, _e1464))), _e1319)) * (1f - (0.6f * _e1470)));
let _e1487 = fGlass;
local_16 = (_e1258 + (mix(((_e1444 * (_e532 + ((_e526 * (0.4f + smoothstep((0.5f - (0.35f * _e1356)), 0.75f, _e1363))) * (0.1f + _e1449)))) * _e1262), _e619, vec3((1f - exp(((_e1301 * -0.07f) * _e450))))) * (_e1260 * _e1473)));
local_18 = (_e1260 * (1f - _e1473));
local_20 = (_e1262 * (1f - (((0.35f * (1f - _e1487)) * step(0.12f, _e1319)) * smoothstep(1.4f, 0.4f, _e1338))));
continue;
} else {
break;
}
continuing {
let _e1658 = local_16;
phi_5076_ = _e1658;
let _e1663 = local_18;
phi_5065_ = _e1663;
let _e1668 = local_20;
phi_5057_ = _e1668;
phi_5050_ = (_e1264 + 1i);
}
}
let _e1498 = ro_2[1u];
let _e1500 = rd_2[1u];
let _e1501 = (-(_e1498) / _e1500);
let _e1503 = rd_2;
let _e1506 = (_e502.xz + (_e1503.xz * _e1501));
param_108 = (_e1506 * vec2<f32>(11f, 6f));
let _e1508 = noise_f((&param_108));
let _e1514 = (mix(vec3<f32>(0.003f, 0.012f, 0.007f), vec3<f32>(0.025f, 0.06f, 0.02f), vec3((_e1508 * _e1508))) * (_e532 + (_e526 * 0.5f)));
let _e1515 = fPale;
phi_5051_ = _e1514;
if (_e1515 > 0f) {
param_109 = (_e1506 * 5f);
let _e1521 = noise_f((&param_109));
param_110 = (_e1506 * 31f);
let _e1525 = noise_f((&param_110));
let _e1529 = fPale;
phi_5051_ = mix(_e1514, ((vec3<f32>(0.8f, 0.78f, 0.74f) * (_e532 + (_e526 * 0.6f))) * ((0.85f + (0.2f * _e1521)) + (0.1f * _e1525))), vec3(_e1529));
}
let _e1533 = phi_5051_;
let _e1534 = fWater;
let _e1677 = local_21;
phi_5072_ = _e1677;
phi_5071_ = _e1533;
if (_e1534 > 0f) {
param_111 = ((_e1506 * vec2<f32>(3f, 5f)) + vec2<f32>(0f, (_e482 * 0.15f)));
let _e1540 = noise_f((&param_111));
param_112 = ((_e1506 * vec2<f32>(7f, 4f)) - vec2<f32>((_e482 * 0.11f), 0f));
let _e1545 = noise_f((&param_112));
let _e1548 = (*p_5)[1u];
let _e1553 = (0.5f * ((_e1540 + _e1545) - 1f));
let _e1561 = given.uLow;
let _e1568 = fWater;
let _e1572 = local_8;
let _e1575 = fWater;
let _e1577 = local_9;
phi_5072_ = mix(_e1577, (0.35f + (0.65f * _e1572)), _e1575);
phi_5071_ = mix(_e1533, ((((_e619 * (0.12f + (0.2f * smoothstep(-0.5f, 0.5f, _e1548)))) * (1f + _e1553)) + vec3<f32>(0.002f, 0.008f, 0.01f)) + (((_e526 + _e550) * 0.12f) * pow(clamp(((0.5f + _e1553) + (0.2f * _e1561)), 0f, 1f), 8f))), vec3(_e1568));
}
let _e1580 = phi_5072_;
let _e1582 = phi_5071_;
let _e1592 = local_10;
let _e1595 = local_11;
let _e1597 = (*p_5)[1u];
let _e1598 = fLow;
let _e1601 = fDown;
let _e1603 = ((_e1597 + (0.42f * _e1598)) - (2f * _e1601));
let _e1605 = fDay;
let _e1613 = mix((_e1595 + (mix((_e1582 * _e1580), _e619, vec3((1f - exp(((_e1501 * -0.07f) * _e450))))) * _e1592)), _e619, vec3(((smoothstep(0.25f, 0.6f, _e1603) * (0.8f - (0.5f * _e1605))) + (0.2f * smoothstep(0.6f, 0.82f, _e1603)))));
let _e1614 = fLow;
phi_5082_ = _e1613;
if (_e1614 > 0f) {
let _e1616 = fLow;
let _e1619 = sky[1u];
phi_5082_ = mix(_e1613, _e619, vec3((smoothstep(0f, 0.3f, _e1616) * smoothstep(-0.06f, -0.02f, _e1619))));
}
let _e1625 = phi_5082_;
let _e1626 = (*p_5);
let _e1627 = (*p_5);
return (_e1625 / vec3((1f + (0.8f * dot(_e1626, _e1627)))));
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_113: vec2<f32>;
var param_114: vec2<f32>;
var param_115: vec3<f32>;
var phi_5183_: vec3<f32>;
let _e366 = given.uOwn[0i];
fNarrow = max(_e366, 0f);
fBroad = max(-(_e366), 0f);
let _e372 = given.uOwn[2i];
fPale = max(_e372, 0f);
fWater = max(-(_e372), 0f);
let _e378 = given.uOwn[3i];
fDown = max(_e378, 0f);
fLow = max(-(_e378), 0f);
let _e384 = given.uOwn[4i];
fRows = max(_e384, 0f);
fClump = max(-(_e384), 0f);
let _e390 = given.uOwn[5i];
fInk = max(_e390, 0f);
fGlass = max(-(_e390), 0f);
let _e396 = given.uOwn[6i];
fDay = max(_e396, 0f);
fNight = max(-(_e396), 0f);
let _e402 = given.uOwn[7i];
fTwist = max(_e402, 0f);
fFrill = max(-(_e402), 0f);
let _e407 = given.uVar;
if (_e407 < 0.5f) {
let _e409 = (*p_6);
param_113 = _e409;
let _e410 = fMeadow_f((&param_113));
phi_5183_ = _e410;
} else {
let _e411 = (*p_6);
param_114 = _e411;
let _e412 = fBloom_f((&param_114));
phi_5183_ = _e412;
}
let _e414 = phi_5183_;
param_115 = (_e414 * 1.1f);
let _e416 = screenOf_f((&param_115));
return _e416;
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_116: f32;
var phi_5184_: f32;
let _e364 = given.uStand[0u];
param_116 = _e364;
let _e365 = rot_f((&param_116));
let _e366 = (*p_7);
(*p_7) = (_e365 * _e366);
let _e370 = given.uBend[0u];
if (_e370 > 1.5f) {
let _e372 = (6.2831855f / _e370);
let _e373 = (*p_7);
let _e374 = length(_e373);
if (_e374 > 0.00001f) {
let _e377 = (*p_7)[1u];
let _e379 = (*p_7)[0u];
phi_5184_ = atan2(_e377, _e379);
} else {
phi_5184_ = 0f;
}
let _e382 = phi_5184_;
let _e389 = abs(((_e382 - (floor((_e382 / _e372)) * _e372)) - (3.1415927f / _e370)));
(*p_7) = (vec2<f32>(cos(_e389), sin(_e389)) * _e374);
}
let _e396 = given.uBend[1u];
let _e398 = (*p_7);
let _e399 = (*p_7);
let _e404 = (*p_7);
(*p_7) = (_e404 * max(0.2f, (1f + ((0.55f * _e396) * dot(_e398, _e399)))));
let _e408 = given.uBend[2u];
let _e411 = (*p_7)[1u];
let _e414 = given.uTime;
let _e418 = (*p_7)[1u];
let _e426 = (*p_7)[0u];
let _e431 = (*p_7)[0u];
let _e440 = (*p_7);
(*p_7) = (_e440 + (vec2<f32>((sin(((_e411 * 9f) + (_e414 * 0.53f))) + (0.6f * sin(((_e418 * 21f) - (_e414 * 0.71f))))), (sin(((_e426 * 8f) - (_e414 * 0.47f))) + (0.6f * sin(((_e431 * 19f) + (_e414 * 0.67f)))))) * (0.02f * _e408)));
let _e442 = (*p_7);
let _e445 = given.uStand[3u];
let _e449 = given.uStand;
return ((_e442 / vec2(_e445)) + _e449.yz);
}
fn main_1() {
var param_117: vec2<f32>;
var param_118: vec2<f32>;
var param_119: vec3<f32>;
var param_120: vec2<f32>;
var param_121: vec3<f32>;
var param_122: f32;
var param_123: vec3<f32>;
var param_124: vec2<f32>;
var phi_5040_: vec2<f32>;
var phi_5041_: vec3<f32>;
let _e369 = gl_FragCoord_1[0u];
let _e372 = given.uRes[1u];
let _e374 = gl_FragCoord_1[1u];
let _e376 = gl_FragCoord_1;
let _e381 = vec4<f32>(_e369, (_e372 - _e374), _e376.z, _e376.w).xy;
let _e383 = given.uRes;
let _e387 = ((_e381 - (_e383 * 0.5f)) / vec2(_e372));
let _e389 = given.uSize;
let _e392 = (_e387 / vec2((0.5f + _e389)));
let _e394 = given.uWorld;
let _e395 = (_e394 > 0.5f);
phi_5040_ = _e392;
if _e395 {
param_117 = _e392;
let _e396 = worldStand_f((&param_117));
phi_5040_ = _e396;
}
let _e398 = phi_5040_;
param_118 = _e398;
let _e399 = render_f((&param_118));
let _e400 = max(_e399, vec3<f32>(0f, 0f, 0f));
phi_5041_ = _e400;
if _e395 {
param_119 = _e400;
param_120 = _e387;
let _e401 = worldColour_f((&param_119), (&param_120));
phi_5041_ = _e401;
}
let _e403 = phi_5041_;
param_121 = _e403;
let _e405 = given.uHue;
param_122 = _e405;
let _e406 = hueShift_f((&param_121), (&param_122));
param_123 = _e406;
let _e407 = grade_f((&param_123));
let _e409 = given.uTime;
param_124 = (_e381 + vec2((fract(_e409) * 91.7f)));
let _e414 = hash21_f((&param_124));
let _e419 = clamp((_e407 + vec3(((_e414 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e419.x, _e419.y, _e419.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
