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
var<private> esD: vec2<f32>;
var<private> esT: f32;
var<private> esPen: f32;
var<private> esPx: vec2<f32>;
var<private> esTint: vec4<f32>;
var<private> esDark: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> esCloud: f32;
var<private> esAt: vec2<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e418 = (*p);
(*p) = fract((_e418 * vec2<f32>(105.354f, 406.228f)));
let _e421 = (*p);
let _e422 = (*p);
let _e425 = (*p);
(*p) = (_e425 + vec2(dot(_e421, (_e422 + vec2<f32>(47.04f, 47.04f)))));
let _e429 = (*p)[0u];
let _e431 = (*p)[1u];
return fract((_e429 * _e431));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e418 = (*c);
let _e426 = (*c)[2u];
let _e430 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e418.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e430)) * _e426);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e420 = (*c_1);
let _e425 = (*c_1);
let _e431 = (*c_1)[2u];
let _e433 = (*c_1)[1u];
let _e436 = mix(vec4<f32>(_e420.z, _e420.y, -1f, 0.6666667f), vec4<f32>(_e425.y, _e425.z, 0f, -0.33333334f), vec4(step(_e431, _e433)));
q = _e436;
let _e439 = (*c_1)[0u];
let _e444 = (*c_1)[0u];
let _e449 = q[0u];
let _e450 = (*c_1)[0u];
r = mix(vec4<f32>(_e436.x, _e436.y, _e436.w, _e439), vec4<f32>(_e444, _e436.y, _e436.z, _e436.x), vec4(step(_e449, _e450)));
let _e455 = r[0u];
let _e457 = r[3u];
let _e459 = r[1u];
let _e461 = (_e455 - min(_e457, _e459));
let _e463 = r[2u];
let _e464 = r[3u];
let _e465 = r[1u];
let _e472 = r[0u];
let _e475 = r[0u];
return vec3<f32>(abs((_e463 + ((_e464 - _e465) / ((6f * _e461) + 0.000001f)))), (_e461 / (_e472 + 0.000001f)), _e475);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4609_: bool;
let _e422 = given.uCalm;
let _e423 = (_e422 <= 0f);
phi_4609_ = _e423;
if _e423 {
let _e425 = given.uPull;
phi_4609_ = (_e425 <= 0f);
}
let _e428 = phi_4609_;
if _e428 {
let _e429 = (*c_2);
return _e429;
}
let _e430 = (*c_2);
param = _e430;
let _e431 = gradeToHsv_f((&param));
h = _e431;
let _e433 = given.uArcMid;
let _e435 = given.uArcWide;
let _e437 = h[0u];
let _e445 = h[1u];
let _e448 = h[2u];
param_1 = vec3<f32>(fract((_e433 + (_e435 * sin((6.2831855f * (_e437 - 0.32f)))))), (_e445 * 0.9f), _e448);
let _e450 = gradeToRgb_f((&param_1));
let _e451 = (*c_2);
let _e453 = given.uPull;
(*c_2) = mix(_e451, _e450, vec3(_e453));
let _e456 = (*c_2);
let _e458 = (*c_2);
(*c_2) = mix(_e458, vec3(dot(_e456, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e422));
let _e462 = min(_e422, 0.5f);
let _e463 = (*c_2);
return ((_e463 * (1f - (0.2f * _e462))) + vec3((0.024f * _e462)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e419 = (*turn);
let _e420 = (_e419 * 6.2831855f);
let _e421 = cos(_e420);
let _e422 = (*c_3);
let _e424 = (*c_3);
let _e429 = (*c_3);
return (((_e422 * _e421) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e424) * sin(_e420))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e429)) * (1f - _e421)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e418 = (*c_4);
return dot(_e418, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4888_: f32;
var phi_4889_: vec3<f32>;
var phi_4890_: f32;
let _e422 = (*c_5);
let _e426 = given.uTouch[0u];
(*c_5) = (min(_e422, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e426)));
let _e430 = (*c_5);
let _e433 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e430, vec3((1f + (select(1.1f, 0.7f, (_e433 < 0f)) * _e433)))), vec3<f32>(0f, 0f, 0f));
let _e441 = (*c_5);
param_2 = _e441;
let _e442 = worldLight_f((&param_2));
let _e445 = given.uTouch[3u];
phi_4888_ = _e442;
if (_e445 > 0f) {
let _e447 = (*c_5);
(*c_5) = max((_e447 + vec3((_e445 * (1f - (2f * min(_e442, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e455 = (*c_5);
param_3 = _e455;
let _e456 = worldLight_f((&param_3));
phi_4888_ = _e456;
}
let _e458 = phi_4888_;
let _e460 = given.uToned;
if (_e460 > 0f) {
let _e462 = clamp(_e458, 0f, 1f);
if (_e462 < 0.5f) {
let _e466 = given.uTones[0i];
let _e469 = given.uTones[1i];
phi_4889_ = mix(_e466, _e469, vec3(smoothstep(0f, 0.5f, _e462)));
} else {
let _e475 = given.uTones[1i];
let _e478 = given.uTones[2i];
phi_4889_ = mix(_e475, _e478, vec3(smoothstep(0.5f, 1f, _e462)));
}
let _e483 = phi_4889_;
let _e484 = (*c_5);
(*c_5) = mix(_e484, _e483, vec3(_e460));
}
let _e487 = (*c_5);
param_4 = _e487;
let _e488 = worldLight_f((&param_4));
let _e490 = (*c_5);
let _e493 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e488), _e490, vec3((1f + (select(1.2f, 1f, (_e493 < 0f)) * _e493)))), vec3<f32>(0f, 0f, 0f));
let _e503 = given.uMist[3u];
if (_e503 > 0f) {
let _e506 = (*p_1)[1u];
let _e508 = clamp((0.5f + _e506), 0f, 1f);
let _e510 = given.uMistFrom;
if (_e510 < 0f) {
phi_4890_ = mix(1f, (1f - _e508), -(_e510));
} else {
phi_4890_ = mix(1f, _e508, _e510);
}
let _e517 = phi_4890_;
let _e518 = (*c_5);
let _e520 = given.uMist;
(*c_5) = mix(_e518, _e520.xyz, vec3(clamp((_e503 * mix(1f, (1.4f * _e517), abs(_e510))), 0f, 1f)));
}
let _e529 = (*c_5);
let _e531 = given.uEdge;
let _e532 = (*p_1);
return (_e529 * (1f - (_e531 * smoothstep(0.3f, 1.05f, length((_e532 * vec2<f32>(0.8f, 1.1f)))))));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e423 = (*p_2);
let _e424 = floor(_e423);
let _e425 = (*p_2);
let _e426 = fract(_e425);
f = ((_e426 * _e426) * (vec2<f32>(3f, 3f) - (_e426 * 2f)));
param_5 = _e424;
let _e431 = hash21_f((&param_5));
param_6 = (_e424 + vec2<f32>(1f, 0f));
let _e433 = hash21_f((&param_6));
let _e435 = f[0u];
param_7 = (_e424 + vec2<f32>(0f, 1f));
let _e438 = hash21_f((&param_7));
param_8 = (_e424 + vec2<f32>(1f, 1f));
let _e440 = hash21_f((&param_8));
let _e441 = f[0u];
let _e444 = f[1u];
return mix(mix(_e431, _e433, _e435), mix(_e438, _e440, _e441), _e444);
}
fn esPaint_f(stone: ptr<function, vec3<f32>>, sunny: ptr<function, f32>) -> vec3<f32> {
var param_9: vec2<f32>;
var f_1: vec2<f32>;
var param_10: vec2<f32>;
var phi_4809_: vec3<f32>;
var phi_4810_: vec3<f32>;
var phi_4812_: vec3<f32>;
var phi_4816_: vec3<f32>;
var phi_4815_: vec3<f32>;
let _e422 = esDark;
let _e423 = esCloud;
let _e426 = (_e422 * (1f - (0.45f * _e423)));
let _e427 = (1f - _e426);
let _e429 = esTint[3u];
if (_e429 > 0.001f) {
let _e431 = esTint;
let _e433 = esTint[3u];
phi_4809_ = (_e431.xyz / vec3(_e433));
} else {
phi_4809_ = vec3<f32>(0.4f, 0.4f, 0.4f);
}
let _e437 = phi_4809_;
let _e441 = (_e437 / vec3(max(dot(_e437, vec3<f32>(0.333f, 0.333f, 0.333f)), 0.05f)));
let _e442 = (*stone);
let _e445 = given.uTone;
let _e450 = (((_e442 * vec3<f32>(0.35f, 0.355f, 0.6f)) * (1.12f - (0.24f * _e445))) * mix(vec3<f32>(1f, 1f, 1f), _e441, vec3<f32>(0.22f, 0.22f, 0.22f)));
let _e451 = (*stone);
let _e452 = esCloud;
let _e457 = (*sunny);
let _e458 = ((_e451 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.72f, 0.75f, 0.86f), vec3((_e452 * 0.8f)))) * _e457);
let _e461 = given.uOwn[4i];
phi_4812_ = _e450;
if (_e461 < 0f) {
let _e463 = esTint[3u];
if (_e463 > 0.001f) {
let _e465 = esTint;
let _e467 = esTint[3u];
phi_4810_ = (_e465.xyz / vec3(_e467));
} else {
phi_4810_ = vec3<f32>(0.4f, 0.4f, 0.4f);
}
let _e471 = phi_4810_;
let _e472 = (*stone);
phi_4812_ = mix(_e450, (mix(_e472, vec3<f32>(0.6f, 0.56f, 0.5f), vec3<f32>(0.35f, 0.35f, 0.35f)) * (vec3<f32>(0.14f, 0.14f, 0.14f) + ((_e471 * 1.15f) * (vec3<f32>(0.55f, 0.55f, 0.55f) + (_e471 * 0.45f))))), vec3(-(_e461)));
}
let _e484 = phi_4812_;
phi_4816_ = _e458;
phi_4815_ = _e484;
if (_e461 > 0f) {
let _e486 = (*stone);
let _e490 = vec3(_e461);
phi_4816_ = mix(_e458, (_e458 * vec3<f32>(0.34f, 0.43f, 0.58f)), _e490);
phi_4815_ = mix(_e484, ((_e486 * vec3<f32>(0.075f, 0.095f, 0.15f)) * mix(vec3<f32>(1f, 1f, 1f), _e441, vec3<f32>(0.4f, 0.4f, 0.4f))), _e490);
}
let _e495 = phi_4816_;
let _e497 = phi_4815_;
let _e500 = given.uOwn[7i];
if (_e500 < 0f) {
let _e502 = esAt;
param_9 = (_e502 * 9f);
let _e504 = noise_f((&param_9));
let _e507 = esAt[0u];
let _e509 = esAt[1u];
let _e512 = esAt[0u];
let _e513 = esAt[1u];
f_1 = abs((fract(((vec2<f32>((_e507 + (0.8f * _e509)), (_e512 - (1.1f * _e513))) * 44f) + vec2((_e504 * 1.3f)))) - vec2<f32>(0.5f, 0.5f)));
let _e525 = given.uRes[1u];
let _e526 = (61.6f / _e525);
let _e528 = clamp((_e426 * 1.5f), 0f, 1f);
let _e532 = clamp(((_e426 * 4f) - 3.3f), 0f, 1f);
let _e535 = f_1[0u];
let _e544 = f_1[1u];
let _e558 = esAt;
param_10 = (_e558 * vec2<f32>(160f, 90f));
let _e560 = noise_f((&param_10));
return mix(mix(_e497, _e495, vec3(_e427)), mix((_e495 * 1.02f), (vec3<f32>(0.1f, 0.105f, 0.14f) * mix(vec3<f32>(1f, 1f, 1f), _e441, vec3<f32>(0.7f, 0.7f, 0.7f))), vec3((max(max((clamp(((((0.27f * _e528) - _e535) / _e526) + 0.5f), 0f, 1f) * clamp((_e528 * 3.2400002f), 0f, 1f)), (0.6f * (clamp(((((0.1f * _e532) - _e544) / _e526) + 0.5f), 0f, 1f) * clamp((_e532 * 1.2f), 0f, 1f)))), smoothstep(0.45f, 0.85f, ((4f * _e427) * _e426))) * (0.75f + (0.25f * _e560))))), vec3(-(_e500)));
}
let _e576 = (_e427 * _e426);
return (mix(_e497, _e495, vec3(_e427)) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(1.06f, 0.98f, 0.9f), vec3((_e576 * 2.4f))));
}
fn esBird_f(q_1: ptr<function, vec2<f32>>, spread: ptr<function, f32>) -> f32 {
let _e420 = (*q_1)[0u];
(*q_1)[0u] = abs(_e420);
let _e422 = (*q_1)[0u];
let _e423 = (*spread);
let _e424 = (_e422 / _e423);
let _e426 = (*q_1)[1u];
let _e440 = (*q_1);
return min(max((abs(((_e426 - (0.5f * _e424)) + ((3.2f * _e424) * _e424))) - (0.036f * clamp((1f - (_e424 * 4f)), 0f, 1f))), (_e424 - 0.25f)), (length(((_e440 * vec2<f32>(3.2f, 1f)) + vec2<f32>(0f, 0.02f))) - 0.075f));
}
fn esLay_f(d: ptr<function, f32>, a: ptr<function, f32>, strength: ptr<function, f32>, tint: ptr<function, vec3<f32>>) {
let _e421 = esPen;
let _e422 = (*a);
let _e426 = esPx[0u];
let _e428 = esPx[1u];
let _e429 = esT;
let _e433 = ((_e421 * max(_e422, 0f)) + (0.5f * (_e426 + (_e428 * _e429))));
let _e435 = (*d);
let _e438 = (*a);
let _e441 = (*strength);
let _e442 = (((1f - smoothstep(-(_e433), _e433, _e435)) * smoothstep(-0.02f, 0.02f, _e438)) * _e441);
let _e443 = (*tint);
let _e449 = esTint;
esTint = (_e449 + (vec4<f32>(_e443.x, _e443.y, _e443.z, 1f) * _e442));
let _e451 = esDark;
esDark = (1f - ((1f - _e451) * (1f - _e442)));
return;
}
fn esBack_f(P: ptr<function, vec3<f32>>, at: ptr<function, vec3<f32>>, e: ptr<function, vec2<f32>>) -> vec3<f32> {
var g: vec2<f32>;
let _e421 = (*P);
let _e423 = (*at);
g = (_e421.xz - _e423.xz);
let _e427 = (*e)[0u];
let _e429 = esD[1u];
let _e432 = (*e)[1u];
let _e434 = esD[0u];
let _e436 = ((_e427 * _e429) - (_e432 * _e434));
let _e438 = g[0u];
let _e439 = esD[1u];
let _e442 = g[1u];
let _e443 = esD[0u];
let _e447 = (*e)[0u];
let _e448 = g[1u];
let _e450 = (*e)[1u];
let _e451 = g[0u];
let _e454 = (((_e447 * _e448) - (_e450 * _e451)) / _e436);
let _e456 = (*P)[1u];
let _e458 = (*at)[1u];
let _e460 = esT;
return vec3<f32>((((_e438 * _e439) - (_e442 * _e443)) / _e436), ((_e456 - _e458) + (_e454 * _e460)), _e454);
}
fn esBox_f(q_2: ptr<function, vec2<f32>>, b: ptr<function, vec2<f32>>) -> f32 {
let _e419 = (*q_2);
let _e421 = (*b);
(*q_2) = (abs(_e419) - _e421);
let _e423 = (*q_2);
let _e427 = (*q_2)[0u];
let _e429 = (*q_2)[1u];
return (length(max(_e423, vec2<f32>(0f, 0f))) + min(max(_e427, _e429), 0f));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_347_: bool;
var phi_354_: bool;
var phi_361_: bool;
let _e419 = (*uv)[0u];
let _e420 = (_e419 < 0f);
phi_347_ = _e420;
if !(_e420) {
let _e422 = (*uv)[0u];
phi_347_ = (_e422 > 1f);
}
let _e425 = phi_347_;
phi_354_ = _e425;
if !(_e425) {
let _e428 = (*uv)[1u];
phi_354_ = (_e428 < 0f);
}
let _e431 = phi_354_;
phi_361_ = _e431;
if !(_e431) {
let _e434 = (*uv)[1u];
phi_361_ = (_e434 > 1f);
}
let _e437 = phi_361_;
if _e437 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e438 = (*uv);
let _e439 = textureSample(uMapT, uMapS, _e438);
return _e439;
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e418 = (*a_1);
let _e419 = cos(_e418);
let _e420 = (*a_1);
let _e421 = sin(_e420);
return mat2x2<f32>(vec2<f32>(_e419, -(_e421)), vec2<f32>(_e421, _e419));
}
fn esP_f(x: ptr<function, f32>) -> f32 {
let _e418 = (*x);
return max(_e418, 0f);
}
fn esTurned_f(q_3: ptr<function, vec2<f32>>, k: ptr<function, i32>, lv: ptr<function, f32>) -> f32 {
var c_6: vec2<f32>;
var param_11: f32;
var v: vec2<f32>;
var param_12: f32;
var param_13: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
let _e427 = (*k);
if (_e427 == 0i) {
let _e429 = (*q_3);
let _e430 = (_e429 - vec2<f32>(0f, 0.5f));
c_6 = _e430;
let _e431 = length(_e430);
let _e433 = c_6[1u];
let _e435 = c_6[0u];
let _e440 = given.uTime;
let _e447 = (_e431 - 0.46f);
return min(min(min((abs(_e447) - 0.026f), max((abs((((fract(((atan2(_e433, (_e435 + 0.00001f)) * 1.9098593f) + (_e440 * 0.02f))) - 0.5f) * 0.5235988f) * _e431)) - 0.013f), _e447)), (abs((_e431 - 0.24f)) - 0.012f)), (_e431 - 0.07f));
}
let _e460 = (*k);
if (_e460 == 1i) {
let _e463 = (*q_3)[1u];
param_11 = (0.94f - _e463);
let _e466 = esP_f((&param_11));
let _e475 = (*lv);
let _e481 = (*q_3)[0u];
let _e489 = (*q_3);
let _e491 = given.uTime;
let _e495 = (*lv);
let _e503 = (*q_3);
return min(min(max(((abs(_e481) - ((0.07f + (0.13f * (1f - smoothstep(0.45f, 0.62f, (_e463 - 0.32f))))) + ((0.2f * exp(((0.32f - _e463) * 6f))) * (1f + (0.2f * _e475))))) * 0.75f), (abs((_e463 - 0.6f)) - 0.28f)), (length((_e489 - vec2<f32>(((0.06f * sin((_e491 * 0.9f))) * (0.3f + _e495)), 0.3f))) - 0.06f)), min((abs((length((_e503 - vec2<f32>(0f, 0.95f))) - 0.06f)) - 0.018f), (1f + _e466)));
}
let _e512 = (*k);
if (_e512 == 2i) {
let _e514 = (*q_3);
let _e516 = given.uTime;
param_12 = (0.5f + (0.08f * sin((_e516 * 0.4f))));
let _e527 = rot_f((&param_12));
v = (_e527 * (_e514 - vec2<f32>(0.45f, (0.82f + (0.03f * sin((_e516 * 0.5f)))))));
let _e530 = v[0u];
let _e534 = v[1u];
let _e537 = v[1u];
let _e544 = v[1u];
let _e548 = v[0u];
let _e549 = v[1u];
let _e559 = v[1u];
let _e565 = v[1u];
let _e568 = v[1u];
let _e574 = (*q_3)[0u];
let _e576 = (*q_3)[1u];
let _e582 = (*q_3)[1u];
return min(min(((((abs(_e530) * 1.25f) + (abs((_e534 + 0.04f)) * select(0.75f, 1.3f, (_e537 > -0.04f)))) - 0.27f) * 0.7f), max(max(((abs((_e548 - ((0.06f * sin(((_e549 * 13f) + (_e516 * 0.9f)))) * clamp(((_e544 + 0.35f) * -1.6129032f), 0f, 1f)))) - 0.008f) - (0.03f * step(fract((_e559 * 7f)), 0.3f))), (_e565 + 0.3f)), (-1f - _e568))), max(((abs((_e574 - (0.55f * _e576))) * 0.86f) - 0.006f), (abs((_e582 - 0.4f)) - 0.4f)));
}
let _e588 = (*k);
if (_e588 == 3i) {
let _e591 = (*q_3)[1u];
let _e596 = given.uLoop;
param_13 = vec2<f32>(_e596, (0.05f + (0.1f * clamp(floor((_e591 * 10f)), 0f, 9f))));
let _e600 = piece_f((&param_13));
let _e602 = (*q_3)[1u];
let _e605 = (*q_3)[0u];
let _e608 = (*q_3)[0u];
let _e610 = (0.17f * sin((_e602 * 22f)));
let _e619 = (*q_3)[0u];
let _e625 = (*q_3)[1u];
return max(min(min((abs(_e605) - 0.018f), (((abs((_e608 - _e610)) - 0.016f) - (0.02f * clamp(_e600.w, 0f, 1f))) * 0.4f)), ((abs((_e619 + _e610)) - 0.012f) * 0.4f)), (abs((_e625 - 0.5f)) - 0.5f));
}
let _e630 = (*q_3);
let _e632 = given.uHits;
let _e639 = length((_e630 - vec2<f32>(0f, (0.62f + ((1.2f * _e632) * (1f - _e632))))));
let _e645 = (*q_3);
param_14 = (_e645 - vec2<f32>(0f, 0.18f));
param_15 = vec2<f32>(0.011f, 0.18f);
let _e647 = esBox_f((&param_14), (&param_15));
return min(min((abs((_e639 - 0.25f)) - 0.035f), (_e639 - 0.15f)), _e647);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e418 = (*n);
return fract((sin((_e418 * 127.1f)) * 43758.547f));
}
fn esGrown_f(q_4: ptr<function, vec2<f32>>, k_1: ptr<function, i32>, lv_1: ptr<function, f32>) -> f32 {
var t: vec2<f32>;
var b_1: vec2<f32>;
var param_16: f32;
var param_17: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: f32;
var v_1: vec2<f32>;
var param_21: f32;
var param_22: vec2<f32>;
var f_2: vec2<f32>;
var param_23: f32;
var param_24: f32;
var c_7: vec2<f32>;
var phi_4789_: f32;
var phi_4788_: i32;
var local: f32;
var phi_4787_: f32;
var phi_4786_: i32;
var local_1: f32;
var local_2: f32;
var local_3: f32;
let _e435 = given.uTime;
let _e438 = (*q_4)[1u];
let _e443 = (*q_4)[1u];
let _e444 = ((0.02f * sin(((_e435 * 0.6f) + (_e438 * 3f)))) * _e443);
let _e445 = (*k_1);
if (_e445 == 0i) {
let _e447 = (*q_4);
let _e448 = (*q_4)[1u];
t = (_e447 - vec2<f32>((0.05f * sin((_e448 * 4f))), 0f));
let _e454 = (*q_4);
let _e457 = t[0u];
let _e460 = (*q_4)[1u];
let _e463 = (*q_4)[1u];
let _e466 = t[0u];
let _e469 = t[1u];
param_16 = (_e469 - 0.36f);
let _e471 = esP_f((&param_16));
let _e474 = t[1u];
b_1 = vec2<f32>((abs(_e466) - (0.5f * _e471)), (_e474 - 0.62f));
let _e478 = b_1[0u];
let _e483 = b_1[1u];
let _e491 = (*q_4);
param_17 = ((_e491 * 7f) + vec2<f32>(3f, 3f));
let _e494 = noise_f((&param_17));
let _e498 = (*q_4);
param_18 = ((_e498 * 17f) + vec2<f32>((_e435 * 0.05f), 0f));
let _e503 = noise_f((&param_18));
let _e507 = (*q_4);
param_19 = ((_e507 * 21f) + vec2<f32>(9f, 9f));
let _e510 = noise_f((&param_19));
return min(min(max(((abs(_e457) - 0.055f) + (0.03f * _e460)), (_e463 - 0.9f)), max(((abs(_e478) * 0.9f) - 0.018f), (abs(_e483) - 0.26f))), (max((((length(((_e454 - vec2<f32>(0.02f, 0.74f)) * vec2<f32>(0.85f, 1.1f))) - 0.34f) + (0.3f * (_e494 - 0.4f))) + (0.2f * (_e503 - 0.5f))), (0.2f * (0.36f - _e510))) * 0.55f));
}
let _e516 = (*k_1);
if (_e516 == 1i) {
let _e519 = (*q_4)[0u];
phi_4789_ = 1f;
phi_4788_ = -1i;
loop {
let _e525 = phi_4789_;
let _e527 = phi_4788_;
local = _e525;
if (_e527 < 2i) {
let _e531 = clamp((clamp(floor(((_e519 * 10f) + 0.5f)), -3f, 3f) + f32(_e527)), -3f, 3f);
param_20 = (_e531 + 5f);
let _e533 = hash11_f((&param_20));
let _e535 = (0.72f + (0.28f * _e533));
let _e536 = (*q_4)[0u];
let _e540 = (*q_4)[1u];
let _e542 = (*q_4)[1u];
let _e548 = (((_e536 - (_e531 * 0.075f)) - (((_e531 * 0.09f) * _e540) * _e542)) - (_e444 * (1f + (_e531 * 0.3f))));
let _e551 = (*q_4)[1u];
let _e555 = (*q_4)[1u];
let _e562 = (*lv_1);
let _e568 = (*q_4)[1u];
let _e571 = (*q_4)[1u];
let _e577 = (*q_4)[1u];
let _e581 = (*q_4)[1u];
local_2 = min(min(min(_e525, max((abs(_e548) - 0.009f), (_e551 - _e535))), ((length(vec2<f32>(_e548, (((_e555 - _e535) + 0.12f) * 0.28f))) - 0.027f) - (0.01f * _e562))), max((abs(((_e548 - ((_e531 * 0.04f) * _e568)) - (0.05f * sin((_e571 * 4f))))) - (0.014f * (1f - _e577))), (_e581 - 0.75f)));
continue;
} else {
break;
}
continuing {
let _e812 = local_2;
phi_4789_ = _e812;
phi_4788_ = (_e527 + 1i);
}
}
let _e587 = local;
return (_e587 * 0.9f);
}
let _e589 = (*k_1);
if (_e589 == 2i) {
param_21 = 0.85f;
let _e591 = rot_f((&param_21));
let _e592 = (*q_4);
v_1 = (_e591 * (_e592 - vec2<f32>((0.1f + _e444), 0.2f)));
let _e598 = v_1[0u];
let _e600 = v_1[0u];
let _e604 = v_1[1u];
v_1[1u] = (_e604 + (((0.35f * _e598) * _e600) - 0.1f));
let _e606 = v_1;
let _e607 = v_1[0u];
let _e616 = v_1[0u];
let _e618 = v_1[1u];
let _e626 = v_1[1u];
let _e631 = v_1[1u];
let _e638 = (*q_4)[0u];
let _e639 = (*q_4)[1u];
let _e644 = (*q_4)[1u];
return min(max(((length(((_e606 * vec2<f32>(1f, (2.3f + (0.8f * _e607)))) - vec2<f32>(0.5f, 0f))) - 0.5f) * 0.45f), ((0.022f - ((abs((fract(((_e616 * 9f) - (abs(_e618) * 5f))) - 0.5f)) * 0.1f) * smoothstep(0.02f, 0.09f, abs(_e626)))) - (0.02f * step(abs(_e631), 0.02f)))), max((abs((_e638 - (0.1f * _e639))) - 0.014f), (_e644 - 0.5f)));
}
let _e648 = (*k_1);
if (_e648 == 3i) {
let _e650 = (*q_4)[1u];
let _e652 = floor((_e650 * 8f));
let _e653 = (*q_4)[1u];
let _e662 = (0.008f * exp((-900f * pow(abs((_e653 - ((clamp(_e652, 1f, 7f) + 0.5f) * 0.125f))), 2f))));
let _e664 = (*q_4)[0u];
let _e670 = (*q_4)[0u];
let _e678 = (*q_4)[1u];
phi_4787_ = max(min(((abs(((_e664 - 0.07f) - _e444)) - 0.017f) - _e662), ((abs(((_e670 + 0.09f) + (_e444 * 0.6f))) - 0.012f) - _e662)), (_e678 - 1f));
phi_4786_ = -1i;
loop {
let _e682 = phi_4787_;
let _e684 = phi_4786_;
local_1 = _e682;
if (_e684 < 2i) {
let _e688 = clamp((_e652 + f32(_e684)), 1f, 7f);
let _e693 = ((_e688 - (floor((_e688 / 2f)) * 2f)) * 2f);
let _e694 = (_e693 - 1f);
let _e696 = given.uLoop;
param_22 = vec2<f32>(_e696, (0.05f + (0.12f * _e688)));
let _e700 = piece_f((&param_22));
let _e702 = (1f - _e693);
param_23 = (_e702 * 0.5f);
let _e704 = rot_f((&param_23));
let _e705 = (*q_4);
let _e706 = (0.07f + _e444);
f_2 = ((_e704 * (_e705 - vec2<f32>((_e706 - (0.16f * step(_e694, 0f))), ((_e688 + 0.5f) * 0.125f)))) * vec2<f32>(_e694, 1f));
let _e718 = f_2[0u];
f_2[0u] = (_e718 - 0.15f);
let _e720 = f_2[0u];
let _e723 = f_2[1u];
param_24 = (_e694 * 0.8f);
let _e734 = rot_f((&param_24));
let _e735 = (*q_4);
f_2 = ((_e734 * (_e735 - vec2<f32>((_e706 - (0.16f * step(0f, _e694))), ((_e688 + 0.35f) * 0.125f)))) * vec2<f32>(_e702, 1f));
let _e746 = f_2[0u];
f_2[0u] = (_e746 - 0.13f);
let _e748 = f_2[0u];
let _e750 = f_2[1u];
local_3 = min(min(_e682, (((abs(_e720) + (abs(_e723) * (6f - (2.5f * clamp(_e700.w, 0f, 1f))))) - 0.17f) * 0.2f)), (((abs(_e748) + (abs(_e750) * 7f)) - 0.15f) * 0.16f));
continue;
} else {
break;
}
continuing {
let _e817 = local_3;
phi_4787_ = _e817;
phi_4786_ = (_e684 + 1i);
}
}
let _e759 = local_1;
return _e759;
}
let _e760 = (*q_4);
let _e762 = given.uHits;
let _e768 = (_e760 - vec2<f32>(_e444, (0.7f + ((0.6f * _e762) * (1f - _e762)))));
c_7 = _e768;
let _e770 = c_7[1u];
let _e772 = c_7[0u];
let _e776 = length(_e768);
let _e781 = (((fract(((atan2(_e770, (_e772 + 0.00001f)) + 0.2f) * 3.8197186f)) - 0.5f) * 0.2617994f) * _e776);
let _e784 = (_e776 - 0.27f);
let _e799 = (*q_4)[0u];
let _e804 = (*q_4)[1u];
return min(min(min(min(max((abs(_e781) - 0.009f), _e784), (length(vec2<f32>(_e781, _e784)) - 0.032f)), (length(vec2<f32>((_e781 * 1.3f), (_e776 - 0.19f))) - 0.024f)), (_e776 - 0.11f)), max((abs((_e799 - (_e444 * 0.5f))) - 0.01f), (abs((_e804 - 0.33f)) - 0.33f)));
}
fn esBall_f(q_5: ptr<function, vec2<f32>>, up: ptr<function, f32>) -> f32 {
var param_25: vec2<f32>;
var param_26: vec2<f32>;
let _e421 = (*q_5);
param_25 = (_e421 - vec2<f32>(0f, 0.2f));
param_26 = vec2<f32>(0.011f, 0.2f);
let _e423 = esBox_f((&param_25), (&param_26));
let _e424 = (*q_5);
let _e425 = (*up);
return min(_e423, (length((_e424 - vec2<f32>(0f, (0.62f + _e425)))) - 0.27f));
}
fn esLadder_f(q_6: ptr<function, vec2<f32>>, grow: ptr<function, f32>) -> f32 {
var param_27: vec2<f32>;
let _e421 = (*q_6)[1u];
let _e423 = (0.15f - (0.055f * _e421));
let _e425 = (*q_6)[0u];
let _e430 = (*q_6)[1u];
let _e433 = clamp(floor((_e430 * 10f)), 0f, 9f);
let _e435 = given.uLoop;
param_27 = vec2<f32>(_e435, (0.05f + (0.1f * _e433)));
let _e439 = piece_f((&param_27));
let _e441 = (*q_6)[1u];
let _e448 = (*grow);
let _e451 = (*q_6)[0u];
let _e456 = (*q_6)[1u];
return max(min((abs((abs(_e425) - _e423)) - 0.014f), max(((abs((_e441 - ((_e433 + 0.5f) * 0.1f))) - 0.006f) - ((0.016f * _e439.w) * _e448)), (abs(_e451) - _e423))), (abs((_e456 - 0.5f)) - 0.5f));
}
fn esFlag_f(q_7: ptr<function, vec2<f32>>, stir: ptr<function, f32>) -> f32 {
var param_28: vec2<f32>;
var param_29: vec2<f32>;
var phi_4785_: f32;
let _e422 = given.uVar;
let _e423 = (_e422 > 0.5f);
let _e424 = (*q_7);
param_28 = (_e424 - vec2<f32>(0f, 0.5f));
param_29 = vec2<f32>(select(0.016f, 0.011f, _e423), 0.5f);
let _e428 = esBox_f((&param_28), (&param_29));
let _e429 = select(1.2f, 0.9f, _e423);
let _e430 = (*q_7);
let _e436 = (*q_7)[0u];
let _e437 = (_e436 / _e429);
let _e438 = (*stir);
let _e443 = given.uTime;
let _e448 = clamp(_e437, 0f, 1f);
let _e456 = (*q_7)[1u];
let _e460 = abs(((_e456 - select(0.85f, 0.8f, _e423)) - (((((0.02f + (0.05f * _e438)) * sin(((_e437 * 5.5f) - (_e443 * 0.9f)))) * _e448) * select(0.6f, 1f, _e423)) - ((0.05f * _e437) * _e437))));
if _e423 {
phi_4785_ = (0.2f - (0.06f * _e448));
} else {
phi_4785_ = (0.115f - (0.03f * _e448));
}
let _e466 = phi_4785_;
let _e468 = (*q_7)[0u];
let _e470 = (*q_7)[0u];
return min(min(_e428, (length((_e430 - vec2<f32>(0f, 1.02f))) - 0.035f)), max((_e460 - _e466), max(-(_e468), ((_e470 - _e429) + (0.25f * max(0f, (1f - (_e460 * select(11f, 6f, _e423)))))))));
}
fn esVase_f(q_8: ptr<function, vec2<f32>>, full: ptr<function, f32>) -> f32 {
let _e420 = (*q_8)[1u];
let _e421 = clamp(_e420, 0f, 1f);
let _e422 = (*full);
let _e440 = (*q_8)[0u];
let _e444 = (*q_8)[1u];
let _e449 = (*q_8);
return min(max(((abs(_e440) - ((0.085f + (((0.19f + (0.07f * _e422)) * smoothstep(0.02f, 0.42f, _e421)) * (1f - smoothstep(0.4f, 0.82f, _e421)))) + ((0.035f * (1f - smoothstep(0f, 0.07f, _e421))) + ((0.05f * smoothstep(0.9f, 1f, _e421)) * _e421)))) * 0.85f), (abs((_e444 - 0.5f)) - 0.5f)), (abs((length(((_e449 - vec2<f32>(0.19f, 0.74f)) * vec2<f32>(1f, 0.8f))) - 0.1f)) - 0.02f));
}
fn esHole_f(q_9: ptr<function, vec2<f32>>) -> f32 {
var phi_4784_: f32;
let _e419 = (*q_9)[1u];
(*q_9)[1u] = (_e419 - 0.56f);
let _e421 = (*q_9)[1u];
if (_e421 > 0f) {
let _e423 = (*q_9);
phi_4784_ = (length(_e423) - 0.25f);
} else {
let _e427 = (*q_9)[0u];
phi_4784_ = (abs(_e427) - 0.25f);
}
let _e431 = phi_4784_;
return _e431;
}
fn esArch_f(q_10: ptr<function, vec2<f32>>) -> f32 {
var param_30: vec2<f32>;
var param_31: vec2<f32>;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: vec2<f32>;
let _e424 = (*q_10);
param_30 = (_e424 - vec2<f32>(0.06f, 0.3f));
param_31 = vec2<f32>(0.5f, 0.665f);
let _e426 = esBox_f((&param_30), (&param_31));
let _e427 = (*q_10);
param_32 = _e427;
let _e428 = esHole_f((&param_32));
let _e429 = (*q_10);
param_33 = (_e429 - vec2<f32>(0.12f, 0f));
let _e431 = esHole_f((&param_33));
let _e435 = (*q_10);
param_34 = (_e435 - vec2<f32>(0.06f, 0.93f));
param_35 = vec2<f32>(0.56f, 0.035f);
let _e437 = esBox_f((&param_34), (&param_35));
return min(max(_e426, -(max(_e428, _e431))), _e437);
}
fn esOne_f(P_1: ptr<function, vec3<f32>>, at_1: ptr<function, vec4<f32>>, e_1: ptr<function, vec2<f32>>, k_2: ptr<function, i32>, lv_2: ptr<function, f32>, rest: ptr<function, f32>) {
var param_36: f32;
var param_37: f32;
var r_1: vec3<f32>;
var param_38: vec3<f32>;
var param_39: vec3<f32>;
var param_40: vec2<f32>;
var q_11: vec2<f32>;
var param_41: vec2<f32>;
var param_42: vec2<f32>;
var param_43: f32;
var param_44: vec2<f32>;
var param_45: f32;
var param_46: vec2<f32>;
var param_47: f32;
var param_48: vec2<f32>;
var param_49: f32;
var param_50: vec2<f32>;
var param_51: i32;
var param_52: f32;
var param_53: vec2<f32>;
var param_54: i32;
var param_55: f32;
var param_56: f32;
var param_57: f32;
var param_58: f32;
var param_59: vec3<f32>;
var phi_4790_: vec2<f32>;
var phi_4791_: f32;
var phi_4792_: f32;
var phi_4802_: f32;
var phi_2043_: bool;
var phi_4793_: f32;
var phi_4794_: f32;
var phi_4795_: f32;
var phi_4796_: f32;
var phi_4797_: f32;
var phi_4798_: f32;
let _e449 = (*k_2);
if (_e449 == 4i) {
let _e453 = given.uOwn[1i];
let _e457 = given.uOwn[5i];
let _e463 = (*at_1)[3u];
(*at_1)[3u] = (_e463 * (1f + (0.6f * max(abs(_e453), abs(_e457)))));
let _e466 = given.uVar;
if (_e466 < 0.5f) {
if (_e457 < 0f) {
phi_4790_ = (vec2<f32>(-0.3f, 0.5f) * -(_e457));
} else {
phi_4790_ = (vec2<f32>(-0.25f, 0.1f) * _e457);
}
let _e473 = phi_4790_;
let _e474 = (*at_1);
let _e476 = (_e474.xz + _e473);
(*at_1)[0u] = _e476.x;
(*at_1)[2u] = _e476.y;
}
}
let _e482 = (*at_1)[3u];
let _e483 = (*lv_2);
let _e489 = given.uOwn[0i];
param_36 = -(_e489);
let _e491 = esP_f((&param_36));
let _e492 = (*k_2);
let _e497 = (*k_2);
param_37 = _e489;
let _e500 = esP_f((&param_37));
let _e503 = ((_e482 * (0.8f + (0.2f * _e483))) * ((1f + (_e491 * select(0.6f, 0.9f, (_e492 == 0i)))) - (select(0.35f, 0.15f, (_e497 == 0i)) * _e500)));
let _e504 = (*P_1);
param_38 = _e504;
let _e505 = (*at_1);
param_39 = _e505.xyz;
let _e507 = (*e_1);
param_40 = _e507;
let _e508 = esBack_f((&param_38), (&param_39), (&param_40));
r_1 = _e508;
q_11 = (_e508.xy / vec2(_e503));
phi_4802_ = 1f;
if (_e489 > 0f) {
let _e513 = (*k_2);
if (_e513 == 0i) {
let _e517 = given.uOwn[1i];
phi_4791_ = (0.06f - (0.06f * abs(_e517)));
} else {
phi_4791_ = 0f;
}
let _e522 = phi_4791_;
let _e523 = (*k_2);
if (_e523 == 0i) {
let _e527 = given.uOwn[1i];
phi_4792_ = (0.99f + (0.03f * abs(_e527)));
} else {
let _e531 = (*k_2);
phi_4792_ = select(1.6f, 2.2f, (_e531 == 2i));
}
let _e535 = phi_4792_;
let _e536 = (*k_2);
let _e538 = select(3f, 8f, (_e536 == 0i));
let _e540 = q_11[0u];
let _e546 = clamp(floor((((_e540 - _e522) / _e535) + 0.5f)), -(_e538), _e538);
let _e548 = q_11[0u];
q_11[0u] = (_e548 - (_e546 * _e535));
phi_4802_ = clamp((((_e489 * _e538) - abs(_e546)) + 1f), 0f, 1f);
}
let _e556 = phi_4802_;
let _e558 = q_11[0u];
let _e560 = (abs(_e558) > 1.3f);
phi_2043_ = _e560;
if !(_e560) {
let _e563 = q_11[1u];
phi_2043_ = (_e563 > 1.7f);
}
let _e566 = phi_2043_;
if _e566 {
return;
}
let _e567 = (*k_2);
if (_e567 == 0i) {
let _e569 = q_11;
param_41 = _e569;
let _e570 = esArch_f((&param_41));
phi_4796_ = _e570;
} else {
let _e571 = (*k_2);
if (_e571 == 1i) {
let _e573 = q_11;
param_42 = _e573;
let _e574 = (*lv_2);
param_43 = _e574;
let _e575 = esVase_f((&param_42), (&param_43));
phi_4795_ = _e575;
} else {
let _e576 = (*k_2);
if (_e576 == 2i) {
let _e578 = q_11;
param_44 = _e578;
let _e579 = (*lv_2);
param_45 = _e579;
let _e580 = esFlag_f((&param_44), (&param_45));
phi_4794_ = _e580;
} else {
let _e581 = (*k_2);
if (_e581 == 3i) {
let _e583 = q_11;
param_46 = _e583;
let _e584 = (*lv_2);
param_47 = _e584;
let _e585 = esLadder_f((&param_46), (&param_47));
phi_4793_ = _e585;
} else {
let _e587 = given.uHits;
let _e591 = q_11;
param_48 = _e591;
param_49 = ((1.2f * _e587) * (1f - _e587));
let _e592 = esBall_f((&param_48), (&param_49));
phi_4793_ = _e592;
}
let _e594 = phi_4793_;
phi_4794_ = _e594;
}
let _e596 = phi_4794_;
phi_4795_ = _e596;
}
let _e598 = phi_4795_;
phi_4796_ = _e598;
}
let _e600 = phi_4796_;
let _e603 = given.uOwn[1i];
phi_4798_ = _e600;
if (_e603 != 0f) {
if (_e603 > 0f) {
let _e606 = q_11;
param_50 = _e606;
let _e607 = (*k_2);
param_51 = _e607;
let _e608 = (*lv_2);
param_52 = _e608;
let _e609 = esGrown_f((&param_50), (&param_51), (&param_52));
phi_4797_ = _e609;
} else {
let _e610 = q_11;
param_53 = _e610;
let _e611 = (*k_2);
param_54 = _e611;
let _e612 = (*lv_2);
param_55 = _e612;
let _e613 = esTurned_f((&param_53), (&param_54), (&param_55));
phi_4797_ = _e613;
}
let _e615 = phi_4797_;
phi_4798_ = mix(_e600, _e615, abs(_e603));
}
let _e619 = phi_4798_;
let _e620 = esPen;
let _e621 = (*lv_2);
let _e624 = esPen;
esPen = (_e624 * (1.3f - (0.6f * _e621)));
let _e627 = (*rest);
let _e628 = (*lv_2);
let _e630 = given.uEnergy;
let _e637 = (*k_2);
param_56 = (_e619 * _e503);
let _e639 = r_1[2u];
param_57 = _e639;
param_58 = (mix(_e627, 0.97f, clamp((_e628 * (0.9f + (0.8f * _e630))), 0f, 1f)) * _e556);
let _e642 = given.uKind[_e637];
param_59 = _e642;
esLay_f((&param_56), (&param_57), (&param_58), (&param_59));
esPen = _e620;
return;
}
fn esShadows_f(P_2: ptr<function, vec3<f32>>) {
var param_60: vec3<f32>;
var param_61: vec4<f32>;
var param_62: vec2<f32>;
var param_63: i32;
var param_64: f32;
var param_65: f32;
var param_66: vec3<f32>;
var param_67: vec4<f32>;
var param_68: vec2<f32>;
var param_69: i32;
var param_70: f32;
var param_71: f32;
var param_72: vec3<f32>;
var param_73: vec4<f32>;
var param_74: vec2<f32>;
var param_75: i32;
var param_76: f32;
var param_77: f32;
var param_78: vec3<f32>;
var param_79: vec4<f32>;
var param_80: vec2<f32>;
var param_81: i32;
var param_82: f32;
var param_83: f32;
var param_84: vec3<f32>;
var param_85: vec4<f32>;
var param_86: vec2<f32>;
var param_87: i32;
var param_88: f32;
var param_89: f32;
var param_90: vec3<f32>;
var param_91: vec4<f32>;
var param_92: vec2<f32>;
var param_93: i32;
var param_94: f32;
var param_95: f32;
var param_96: vec3<f32>;
var param_97: vec4<f32>;
var param_98: vec2<f32>;
var param_99: i32;
var param_100: f32;
var param_101: f32;
var param_102: vec3<f32>;
var param_103: vec4<f32>;
var param_104: vec2<f32>;
var param_105: i32;
var param_106: f32;
var param_107: f32;
var param_108: vec3<f32>;
var param_109: vec4<f32>;
var param_110: vec2<f32>;
var param_111: i32;
var param_112: f32;
var param_113: f32;
var param_114: vec3<f32>;
var param_115: vec4<f32>;
var param_116: vec2<f32>;
var param_117: i32;
var param_118: f32;
var param_119: f32;
var r_2: vec3<f32>;
var param_120: vec3<f32>;
var param_121: vec3<f32>;
var param_122: vec2<f32>;
var param_123: f32;
var param_124: f32;
var param_125: f32;
var param_126: vec3<f32>;
var n_1: vec2<f32>;
var g_1: vec2<f32>;
var param_127: vec2<f32>;
var param_128: f32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: vec3<f32>;
var phi_4807_: f32;
var phi_4808_: i32;
let _e495 = given.uVar;
let _e496 = (_e495 > 0.5f);
esDark = 0f;
esTint = vec4<f32>(0f, 0f, 0f, 0f);
let _e498 = given.uPad;
let _e500 = given.uMic;
let _e503 = clamp((_e498 + (0.6f * _e500)), 0f, 1f);
if !(_e496) {
let _e505 = (*P_2);
param_60 = _e505;
param_61 = vec4<f32>(-1.02f, 0f, 1.27f, 0.46f);
param_62 = vec2<f32>(0.5f, 0.86f);
param_63 = 0i;
let _e507 = given.uDrone;
param_64 = _e507;
param_65 = 0.6f;
esOne_f((&param_60), (&param_61), (&param_62), (&param_63), (&param_64), (&param_65));
let _e508 = (*P_2);
param_66 = _e508;
param_67 = vec4<f32>(0.04f, 0f, 1.06f, 0.3f);
param_68 = vec2<f32>(0.5f, 0.86f);
param_69 = 1i;
param_70 = _e503;
param_71 = 0f;
esOne_f((&param_66), (&param_67), (&param_68), (&param_69), (&param_70), (&param_71));
let _e509 = (*P_2);
param_72 = _e509;
param_73 = vec4<f32>(-0.05f, 0f, 1.4f, 0.43f);
param_74 = vec2<f32>(0.3f, 0.95f);
param_75 = 2i;
let _e511 = given.uTexture;
param_76 = _e511;
param_77 = 0f;
esOne_f((&param_72), (&param_73), (&param_74), (&param_75), (&param_76), (&param_77));
let _e512 = (*P_2);
param_78 = _e512;
param_79 = vec4<f32>(-0.85f, 0f, 0.84f, 0.32f);
param_80 = vec2<f32>(0.5f, 0.86f);
param_81 = 3i;
let _e514 = given.uPhrase;
param_82 = _e514;
param_83 = 0.4f;
esOne_f((&param_78), (&param_79), (&param_80), (&param_81), (&param_82), (&param_83));
let _e515 = (*P_2);
param_84 = _e515;
param_85 = vec4<f32>(0.02f, 0f, 0.81f, 0.215f);
param_86 = vec2<f32>(0.5f, 0.86f);
param_87 = 4i;
let _e517 = given.uHits;
param_88 = _e517;
param_89 = 0f;
esOne_f((&param_84), (&param_85), (&param_86), (&param_87), (&param_88), (&param_89));
} else {
let _e518 = (*P_2);
param_90 = _e518;
param_91 = vec4<f32>(-0.41f, 0.29f, 1.06f, 0.4f);
param_92 = vec2<f32>(-0.57f, 0.82f);
param_93 = 0i;
let _e520 = given.uDrone;
param_94 = _e520;
param_95 = 0.6f;
esOne_f((&param_90), (&param_91), (&param_92), (&param_93), (&param_94), (&param_95));
let _e521 = (*P_2);
param_96 = _e521;
param_97 = vec4<f32>(0.2f, 0.22f, 0.8f, 0.26f);
param_98 = vec2<f32>(-0.57f, 0.82f);
param_99 = 1i;
param_100 = _e503;
param_101 = 0f;
esOne_f((&param_96), (&param_97), (&param_98), (&param_99), (&param_100), (&param_101));
let _e522 = (*P_2);
param_102 = _e522;
param_103 = vec4<f32>(0.55f, 0.33f, 1.12f, 0.4f);
param_104 = vec2<f32>(-0.57f, 0.82f);
param_105 = 2i;
let _e524 = given.uTexture;
param_106 = _e524;
param_107 = 0f;
esOne_f((&param_102), (&param_103), (&param_104), (&param_105), (&param_106), (&param_107));
let _e525 = (*P_2);
param_108 = _e525;
param_109 = vec4<f32>(-0.3f, 0.22f, 0.8f, 0.34f);
param_110 = vec2<f32>(-0.57f, 0.82f);
param_111 = 3i;
let _e527 = given.uPhrase;
param_112 = _e527;
param_113 = 0.4f;
esOne_f((&param_108), (&param_109), (&param_110), (&param_111), (&param_112), (&param_113));
let _e528 = (*P_2);
param_114 = _e528;
param_115 = vec4<f32>(0.56f, 0.23f, 0.78f, 0.46f);
param_116 = vec2<f32>(-0.57f, 0.82f);
param_117 = 4i;
let _e530 = given.uHits;
param_118 = _e530;
param_119 = 0f;
esOne_f((&param_114), (&param_115), (&param_116), (&param_117), (&param_118), (&param_119));
}
let _e531 = select(0.27f, 0.09f, _e496);
let _e534 = vec2(_e496);
let _e536 = (*P_2);
param_120 = _e536;
param_121 = select(vec3<f32>(-2.3f, 0f, 1.8f), vec3<f32>(-0.55f, 0.19f, 0.77f), vec3(_e496));
param_122 = select(vec2<f32>(1f, 0f), vec2<f32>(0.985f, -0.172f), _e534);
let _e537 = esBack_f((&param_120), (&param_121), (&param_122));
r_2 = _e537;
let _e539 = r_2[0u];
let _e540 = (_e539 / _e531);
let _e541 = floor(_e540);
if ((_e541 > -1f) && (_e541 < 16f)) {
let _e546 = ((_e540 - _e541) - 0.5f);
let _e552 = r_2[1u];
let _e556 = given.uBands[i32(_e541)];
let _e559 = (_e531 * (0.35f + (1.4f * _e556)));
let _e561 = max(((abs(_e546) * _e531) - (_e531 * 0.07f)), (_e552 - _e559));
let _e562 = r_2[1u];
let _e568 = min(_e561, (abs((_e562 - (_e531 * 0.22f))) - (_e531 * 0.03f)));
let _e571 = given.uOwn[1i];
phi_4807_ = _e568;
if (_e571 != 0f) {
let _e573 = (_e546 * _e531);
let _e578 = r_2[1u];
let _e584 = r_2[1u];
let _e585 = (_e559 * 1.6f);
let _e591 = r_2[1u];
let _e595 = r_2[1u];
phi_4807_ = mix(_e568, select(min(_e561, (length(vec2<f32>(_e573, (_e595 - _e559))) - (_e531 * 0.2f))), (max((abs((_e573 - ((((0.25f * _e531) * sin((_e541 * 2.4f))) * _e578) / _e559))) - ((_e531 * 0.13f) * clamp((1f - (_e584 / _e585)), 0f, 1f))), (_e591 - _e585)) * 0.8f), (_e571 > 0f)), abs(_e571));
}
let _e607 = phi_4807_;
param_123 = _e607;
let _e609 = r_2[2u];
param_124 = _e609;
param_125 = 0.62f;
param_126 = vec3<f32>(0.4f, 0.4f, 0.4f);
esLay_f((&param_123), (&param_124), (&param_125), (&param_126));
}
let _e611 = select(vec2<f32>(3.3f, -0.65f), vec2<f32>(2.8f, -0.45f), _e534);
let _e614 = (_e611 / vec2(length(_e611)));
n_1 = _e614;
phi_4808_ = 0i;
loop {
let _e616 = phi_4808_;
if (_e616 < 3i) {
let _e618 = f32(_e616);
let _e620 = given.uTime;
let _e624 = fract(((_e620 * 0.023f) + (_e618 * 0.07f)));
let _e625 = (*P_2);
let _e638 = ((((_e625.xz - select(vec2<f32>(-1.7f, 1.35f), vec2<f32>(-1.1f, 1.35f), _e534)) - (_e611 * _e624)) - vec2<f32>(0f, ((0.16f * _e618) - ((0.1f * _e618) * _e618)))) / vec2(select(0.55f, 0.6f, _e496)));
g_1 = _e638;
let _e640 = g_1[0u];
let _e642 = n_1[1u];
let _e645 = g_1[1u];
let _e647 = n_1[0u];
param_127 = vec2<f32>(((_e640 * _e642) - (_e645 * _e647)), dot(_e638, _e614));
param_128 = (0.8f + (0.2f * sin((2f * (_e620 + _e618)))));
let _e659 = esBird_f((&param_127), (&param_128));
let _e661 = given.uKeys;
param_129 = _e659;
param_130 = 0.6f;
param_131 = (((0.85f * clamp((_e661 * 1.3f), 0f, 1f)) * smoothstep(0f, 0.08f, _e624)) * (1f - smoothstep(0.92f, 1f, _e624)));
let _e672 = given.uKind[3i];
param_132 = _e672;
esLay_f((&param_129), (&param_130), (&param_131), (&param_132));
continue;
} else {
break;
}
continuing {
phi_4808_ = (_e616 + 1i);
}
}
return;
}
fn hash22_f(p_3: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_133: vec2<f32>;
var param_134: vec2<f32>;
let _e420 = (*p_3);
param_133 = _e420;
let _e421 = hash21_f((&param_133));
let _e422 = (*p_3);
param_134 = ((_e422 + vec2(_e421)) + vec2<f32>(17.3f, 17.3f));
let _e426 = hash21_f((&param_134));
return vec2<f32>(_e421, _e426);
}
fn fbm_f(p_4: ptr<function, vec2<f32>>) -> f32 {
var param_135: vec2<f32>;
var param_136: f32;
var phi_4783_: f32;
var phi_4782_: f32;
var phi_4781_: i32;
var local_4: f32;
var local_5: f32;
var local_6: f32;
phi_4783_ = 0.5f;
phi_4782_ = 0f;
phi_4781_ = 0i;
loop {
let _e421 = phi_4783_;
let _e423 = phi_4782_;
let _e425 = phi_4781_;
local_4 = _e423;
if (_e425 < 5i) {
let _e427 = (*p_4);
param_135 = _e427;
let _e428 = noise_f((&param_135));
param_136 = 0.5f;
let _e431 = rot_f((&param_136));
let _e432 = (*p_4);
(*p_4) = (((_e431 * _e432) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_5 = (_e421 * 0.5f);
local_6 = (_e423 + (_e421 * _e428));
continue;
} else {
break;
}
continuing {
let _e442 = local_5;
phi_4783_ = _e442;
let _e445 = local_6;
phi_4782_ = _e445;
phi_4781_ = (_e425 + 1i);
}
}
let _e439 = local_4;
return _e439;
}
fn esLie_f(g_2: ptr<function, vec2<f32>>) -> f32 {
let _e419 = (*g_2)[0u];
let _e422 = (*g_2)[1u];
let _e429 = (*g_2)[1u];
let _e432 = (*g_2)[0u];
let _e437 = (*g_2)[0u];
let _e439 = (*g_2)[1u];
let _e442 = (*g_2)[1u];
return (((0.085f * sin(((_e419 * 2.3f) + (0.9f * sin((_e422 * 1.4f)))))) * sin((((_e429 * 2.1f) + 0.5f) + (0.4f * _e432)))) + (0.03f * sin((((_e437 * 5.1f) - (_e439 * 3.7f)) + sin((_e442 * 2f))))));
}
fn esRow_f(x_1: ptr<function, f32>, w: ptr<function, f32>) -> f32 {
let _e419 = (*x_1);
let _e425 = (*w);
let _e430 = (*w);
return (clamp(((abs((fract((_e419 * 0.5f)) - 0.5f)) - 0.25f) / max((_e425 * 0.5f), 0.0001f)), -1f, 1f) * clamp((1.6f - (1.2f * _e430)), 0f, 1f));
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_137: f32;
var rd: vec2<f32>;
var param_138: f32;
var P_3: vec3<f32>;
var g_3: vec2<f32>;
var param_139: f32;
var j: vec2<f32>;
var param_140: vec2<f32>;
var c_8: vec2<f32>;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var g_4: vec2<f32>;
var param_146: vec2<f32>;
var param_147: f32;
var param_148: f32;
var param_149: vec2<f32>;
var param_150: vec2<f32>;
var param_151: vec2<f32>;
var param_152: vec2<f32>;
var param_153: vec2<f32>;
var param_154: vec2<f32>;
var param_155: vec2<f32>;
var param_156: vec2<f32>;
var param_157: vec2<f32>;
var param_158: vec2<f32>;
var param_159: vec2<f32>;
var param_160: vec2<f32>;
var param_161: vec2<f32>;
var param_162: vec2<f32>;
var param_163: vec2<f32>;
var param_164: vec2<f32>;
var param_165: f32;
var param_166: vec3<f32>;
var param_167: vec3<f32>;
var param_168: f32;
var param_169: vec2<f32>;
var param_170: vec2<f32>;
var param_171: vec2<f32>;
var param_172: vec2<f32>;
var param_173: f32;
var phi_4817_: f32;
var phi_4879_: f32;
var phi_4834_: vec3<f32>;
var phi_4847_: vec3<f32>;
var phi_4818_: f32;
var phi_4819_: f32;
var phi_4820_: f32;
var phi_4821_: f32;
var phi_4822_: f32;
var phi_4823_: f32;
var phi_4838_: f32;
var phi_4832_: vec3<f32>;
var phi_4848_: vec3<f32>;
var phi_4876_: f32;
var phi_4846_: vec3<f32>;
var phi_4840_: f32;
var phi_4835_: f32;
var phi_4861_: f32;
var phi_4849_: vec3<f32>;
var phi_4851_: vec3<f32>;
var phi_4852_: vec3<f32>;
var phi_4867_: vec3<f32>;
var phi_4863_: f32;
var phi_4869_: vec3<f32>;
let _e462 = given.uVar;
let _e463 = (_e462 > 0.5f);
let _e466 = given.uRes[0u];
let _e469 = given.uRes[1u];
let _e472 = (1f - smoothstep(0.6f, 1.3f, (_e466 / _e469)));
let _e473 = (1.35f * _e472);
let _e474 = (1f + _e473);
let _e475 = (*p_5);
esAt = _e475;
let _e477 = (*p_5)[0u];
let _e483 = (*p_5)[1u];
(*p_5) = vec2<f32>(((_e477 * _e474) - (select(0.055f, 0.05f, _e463) * _e473)), ((((_e483 - 0.385f) * _e474) + 0.385f) + (_e472 * 0.135f)));
let _e492 = given.uOwn[5i];
let _e493 = (_e492 < 0f);
if _e493 {
let _e495 = (*p_5)[1u];
(*p_5)[1u] = (_e495 - (0.24f * _e492));
}
param_137 = _e492;
let _e497 = esP_f((&param_137));
let _e499 = given.uLoop;
let _e500 = (6.2831855f * _e499);
let _e507 = given.uTime;
let _e515 = given.uSpace;
esT = ((0.36f + (0.12f * (0.5f - (0.5f * cos(_e500))))) * (1.2f - (0.4f * _e515)));
let _e521 = given.uOwn[2i];
if (_e521 > 0f) {
phi_4817_ = (-0.95f * _e521);
} else {
phi_4817_ = (-1.5f * _e521);
}
let _e526 = phi_4817_;
let _e528 = esT;
esT = (_e528 * exp2(_e526));
let _e531 = (select(-0.54f, 0.6f, _e463) + ((0.16f * sin(_e500)) + (0.05f * sin((_e507 * 0.03f)))));
esD = vec2<f32>(cos(_e531), sin(_e531));
let _e535 = (_e474 / _e469);
let _e536 = (*p_5)[0u];
rd = vec2<f32>(_e536, 0.72f);
let _e540 = given.uOwn[3i];
param_138 = _e540;
let _e541 = esP_f((&param_138));
if !(_e463) {
let _e543 = (*p_5)[1u];
let _e546 = (1f / (0.78f - min(_e543, 0.39f)));
let _e548 = rd[0u];
let _e551 = rd[1u];
P_3 = vec3<f32>((_e548 * _e546), 0f, (_e551 * _e546));
let _e555 = (*p_5)[1u];
let _e558 = (1f - smoothstep(-(_e535), _e535, (_e555 - 0.385f)));
esPx = (vec2<f32>(_e546, ((_e546 * _e546) * 0.72f)) * _e535);
phi_4879_ = _e558;
if (_e497 > 0f) {
let _e564 = P_3;
let _e565 = (*p_5)[0u];
let _e567 = (*p_5)[1u];
P_3 = mix(_e564, vec3<f32>((_e565 * 1.75f), 0f, (1.26f + (_e567 * 1.7f))), vec3(_e497));
let _e573 = esPx;
esPx = mix(_e573, (vec2<f32>(1.75f, 1.75f) * _e535), vec2(_e497));
phi_4879_ = max(_e558, smoothstep(0f, 0.2f, _e497));
}
let _e580 = phi_4879_;
param_139 = 0.2f;
let _e581 = rot_f((&param_139));
let _e582 = P_3;
g_3 = ((_e581 * _e582.xz) * vec2<f32>(4f, 4f));
let _e587 = g_3[1u];
let _e588 = floor(_e587);
let _e595 = g_3[0u];
g_3[0u] = (_e595 + (0.5f * (_e588 - (floor((_e588 / 2f)) * 2f))));
let _e597 = g_3;
let _e601 = esPx;
j = (smoothstep((vec2<f32>(0.493f, 0.493f) - (_e601 * vec2<f32>(4f, 4f))), vec2<f32>(0.497f, 0.497f), abs((fract(_e597) - vec2<f32>(0.5f, 0.5f)))) * min((vec2<f32>(0.003f, 0.003f) / _e601), vec2<f32>(1f, 1f)));
param_140 = floor(_e597);
let _e609 = hash21_f((&param_140));
let _e615 = j[0u];
let _e617 = j[1u];
let _e618 = max(_e615, _e617);
let _e621 = ((vec3<f32>(0.965f, 0.89f, 0.76f) * (1f + (0.07f * (_e609 - 0.5f)))) * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.87f, 0.84f, 0.86f), vec3(_e618)));
phi_4834_ = _e621;
if (_e541 > 0f) {
phi_4834_ = mix(_e621, vec3<f32>(0.965f, 0.89f, 0.76f), vec3(_e541));
}
let _e626 = phi_4834_;
phi_4847_ = _e626;
if (_e540 < 0f) {
param_141 = 0.2f;
let _e628 = rot_f((&param_141));
let _e629 = P_3;
c_8 = ((_e628 * _e629.xz) * vec2<f32>(5f, 5f));
let _e634 = esPx[0u];
let _e637 = c_8[0u];
param_142 = _e637;
param_143 = (_e634 * 5f);
let _e638 = esRow_f((&param_142), (&param_143));
let _e641 = esPx[1u];
let _e644 = c_8[1u];
param_144 = _e644;
param_145 = (_e641 * 5f);
let _e645 = esRow_f((&param_144), (&param_145));
let _e650 = given.uKind[4i];
phi_4847_ = mix(_e626, (vec3<f32>(0.965f, 0.89f, 0.76f) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.04f, 0.04f, 0.04f) + (_e650 * 0.7f)), vec3((0.5f - ((0.5f * _e638) * _e645))))), vec3(-(_e540)));
}
let _e660 = phi_4847_;
let _e661 = (2f * _e535);
let _e663 = (*p_5)[1u];
let _e668 = (*p_5)[1u];
let _e674 = (*p_5)[1u];
phi_4876_ = _e580;
phi_4846_ = _e660;
phi_4840_ = _e618;
phi_4835_ = (1f + ((1f - _e497) * ((0.07f * smoothstep(0.362f, (0.362f + _e661), _e663)) - ((0.25f * smoothstep((0.366f - _e535), 0.366f, _e668)) * (1f - smoothstep((0.366f + _e661), (0.366f + (3f * _e535)), _e674))))));
} else {
let _e681 = (*p_5)[0u];
let _e684 = (*p_5)[0u];
rd = vec2<f32>(((0.976f * _e681) + 0.196f), ((-0.218f * _e684) + 0.878f));
if (_e497 > 0f) {
let _e689 = (*p_5);
let _e690 = (*p_5)[0u];
let _e693 = (*p_5)[1u];
(*p_5) = mix(_e689, vec2<f32>(((_e690 * 0.62f) + 0.02f), ((_e693 * 0.5f) - 0.02f)), vec2(_e497));
}
let _e699 = (*p_5)[1u];
let _e701 = (0.55f - min(_e699, 0.5f));
let _e703 = rd[1u];
let _e707 = rd[1u];
let _e709 = (((1f / (_e701 + (0.28f * _e703))) * _e707) * 10f);
let _e710 = rd[1u];
let _e714 = rd[1u];
let _e717 = ((((1.07f / (_e701 + (0.28f * _e710))) * _e714) - 1.35f) * 10f);
let _e718 = fwidth(_e709);
let _e719 = fwidth(_e717);
let _e720 = rd[1u];
let _e723 = (_e701 / (_e701 + (0.28f * _e720)));
let _e724 = (_e709 < 10f);
let _e727 = (!(_e724) && (_e717 < -1f));
let _e728 = select(_e717, _e709, _e724);
let _e729 = select(_e719, _e718, _e724);
let _e730 = floor(_e728);
let _e731 = (_e728 - _e730);
if _e724 {
phi_4818_ = (_e730 * 0.028f);
} else {
phi_4818_ = (0.28f + ((_e730 + 1f) * 0.028f));
}
let _e737 = phi_4818_;
phi_4819_ = _e737;
if _e727 {
phi_4819_ = 0.28f;
}
let _e739 = phi_4819_;
let _e740 = !(_e727);
let _e742 = (_e740 && (_e731 > _e723));
if _e742 {
let _e747 = rd[1u];
phi_4820_ = ((((_e730 + 1f) * 0.1f) + select(1.35f, 0f, _e724)) / _e747);
} else {
phi_4820_ = ((1f - _e739) / _e701);
}
let _e752 = phi_4820_;
let _e754 = rd[0u];
let _e758 = rd[1u];
P_3 = vec3<f32>((_e754 * _e752), (1f - (_e701 * _e752)), (_e758 * _e752));
esPx = (vec2<f32>(_e752, ((_e752 * _e752) * 0.9f)) * _e535);
if _e727 {
phi_4821_ = 0f;
} else {
phi_4821_ = (clamp((((_e731 - _e723) / _e729) + 0.5f), 0f, 1f) * clamp(((1f - _e731) / _e729), 0f, 1f));
}
let _e774 = phi_4821_;
if _e727 {
phi_4822_ = 0f;
} else {
phi_4822_ = ((1f - smoothstep(0.03f, 0.05f, _e731)) * smoothstep(0f, _e729, _e731));
}
let _e784 = phi_4822_;
let _e787 = (mix(0.945f, 1.08f, _e774) + (0.06f * _e784));
let _e788 = (_e541 > 0f);
phi_4823_ = _e787;
if _e788 {
phi_4823_ = mix(_e787, mix(0.9f, 1.05f, _e774), _e541);
}
let _e792 = phi_4823_;
phi_4838_ = _e792;
if _e740 {
phi_4838_ = (_e792 * (1f - ((0.22f * (1f - (0.5f * _e541))) * (1f - smoothstep(0f, (0.03f + _e729), abs((_e731 - _e723)))))));
}
let _e805 = phi_4838_;
let _e807 = P_3[0u];
let _e813 = vec2<f32>(((_e807 * 2.9411764f) + (0.37f * _e730)), (_e730 + select(40f, 0f, _e724)));
g_4 = _e813;
param_146 = floor(_e813);
let _e815 = hash21_f((&param_146));
let _e821 = esPx[0u];
let _e825 = g_4[0u];
let _e832 = (smoothstep((0.49f - (_e821 * 2.9411764f)), 0.496f, abs((fract(_e825) - 0.5f))) * min((0.0040800003f / _e821), 1f));
let _e835 = ((vec3<f32>(0.965f, 0.89f, 0.76f) * (1f + (0.06f * (_e815 - 0.5f)))) * (1f - (0.12f * _e832)));
phi_4832_ = _e835;
if _e788 {
phi_4832_ = mix(_e835, vec3<f32>(0.965f, 0.89f, 0.76f), vec3(_e541));
}
let _e839 = phi_4832_;
phi_4848_ = _e839;
if (_e540 < 0f) {
let _e841 = P_3[0u];
let _e846 = esPx[0u];
param_147 = (((_e841 * 6.25f) + _e730) + select(0f, 1f, _e742));
param_148 = (_e846 * 6.25f);
let _e848 = esRow_f((&param_147), (&param_148));
let _e853 = given.uKind[4i];
phi_4848_ = mix(_e839, (vec3<f32>(0.965f, 0.89f, 0.76f) * mix(vec3<f32>(1f, 1f, 1f), (vec3<f32>(0.04f, 0.04f, 0.04f) + (_e853 * 0.7f)), vec3((0.5f - (0.5f * _e848))))), vec3(-(_e540)));
}
let _e863 = phi_4848_;
phi_4876_ = (1f - smoothstep(-(_e729), _e729, (_e717 - 8f)));
phi_4846_ = _e863;
phi_4840_ = _e832;
phi_4835_ = _e805;
}
let _e865 = phi_4876_;
let _e867 = phi_4846_;
let _e869 = phi_4840_;
let _e871 = phi_4835_;
phi_4861_ = _e871;
if (_e541 > 0f) {
let _e874 = P_3;
param_149 = _e874.xz;
let _e876 = esLie_f((&param_149));
let _e877 = P_3;
let _e879 = esD;
param_150 = (_e877.xz - (_e879 * 0.04f));
let _e882 = esLie_f((&param_150));
let _e883 = (_e882 - _e876);
let _e885 = P_3;
let _e886 = _e885.xz;
param_151 = (_e886 * 2.3f);
let _e889 = noise_f((&param_151));
let _e895 = (_e541 * select(1f, 0.35f, _e463));
let _e899 = esPx[0u];
let _e901 = esPx[1u];
let _e913 = P_3[1u];
P_3[1u] = (_e913 + (_e895 * _e876));
phi_4861_ = min((_e871 * (1f - (_e895 * ((_e883 * 18.75f) + ((0.035f * sin(((dot(_e886, vec2<f32>(46f, 21f)) + (5f * _e889)) + (_e876 * 60f)))) * clamp((1.5f - (70f * max(_e899, _e901))), 0f, 1f)))))), mix(9f, 1.12f, _e541));
}
let _e918 = phi_4861_;
let _e921 = given.uOwn[6i];
phi_4849_ = _e867;
if (_e921 < 0f) {
let _e924 = P_3;
param_152 = ((_e924.xz * 2.6f) + vec2<f32>(3f, 3f));
let _e928 = fbm_f((&param_152));
let _e929 = P_3;
param_153 = ((_e929.xz * 4.1f) + vec2((1.5f * _e928)));
let _e935 = noise_f((&param_153));
let _e942 = esPx[0u];
let _e944 = esPx[1u];
let _e950 = max(_e869, (1f - smoothstep(0.003f, (0.008f + (max(_e942, _e944) * 3f)), abs(((_e935 - 0.5f) + (0.35f * (_e928 - 0.5f)))))));
let _e951 = P_3;
param_154 = (_e951.xz * vec2<f32>(60f, 30f));
let _e954 = noise_f((&param_154));
let _e972 = given.uKind[2i];
let _e976 = P_3;
param_155 = (_e976.xz * 70f);
let _e979 = noise_f((&param_155));
let _e987 = P_3;
param_156 = ((_e987.xz * 1.7f) + vec2<f32>(9f, 9f));
let _e991 = noise_f((&param_156));
phi_4849_ = (mix((_e867 * (1f - (((_e921 * -0.55f) * _e950) * (1f - _e541)))), (((vec3<f32>(0.1f, 0.1f, 0.1f) + (_e972 * 0.6f)) * vec3<f32>(0.8f, 0.95f, 0.6f)) * (0.8f + (0.4f * _e979))), vec3((0.8f * (-(_e921) * max(smoothstep(0.54f, 0.66f, ((_e928 + (0.12f * _e954)) - 0.06f)), ((_e950 * 0.8f) * smoothstep(0.3f, 0.5f, _e928))))))) * (1f - ((_e921 * -0.3f) * smoothstep(0.35f, 0.65f, _e991))));
}
let _e997 = phi_4849_;
let _e998 = P_3;
let _e1002 = P_3[1u];
param_157 = ((_e998.xz * 150f) + vec2((_e1002 * 90f)));
let _e1006 = noise_f((&param_157));
let _e1010 = P_3;
param_158 = (_e1010.xz * 37f);
let _e1013 = noise_f((&param_158));
let _e1017 = P_3;
param_159 = (_e1017.xz * 3f);
let _e1020 = noise_f((&param_159));
let _e1025 = (*p_5)[1u];
let _e1026 = (_e1025 - 0.36f);
let _e1029 = mix(vec3<f32>(0.82f, 0.87f, 0.8f), vec3<f32>(0.62f, 0.77f, 0.77f), vec3(smoothstep(0f, 0.16f, _e1026)));
phi_4851_ = _e1029;
if _e493 {
let _e1030 = (*p_5)[0u];
let _e1032 = (*p_5)[1u];
param_160 = (vec2<f32>((_e1030 * 1.5f), (_e1032 * 6f)) + vec2<f32>((-0.01f * _e507), 2f));
let _e1038 = fbm_f((&param_160));
phi_4851_ = mix(_e1029, (mix(_e1029, vec3<f32>(0.97f, 0.94f, 0.88f), vec3((0.75f * smoothstep(0.42f, 0.75f, _e1038)))) * mix(1.06f, 0.86f, clamp((_e1026 * 1.4f), 0f, 1f))), vec3(-(_e492)));
}
let _e1051 = phi_4851_;
let _e1054 = given.uOwn[4i];
phi_4867_ = _e1051;
if (_e1054 > 0f) {
let _e1056 = esAt;
let _e1057 = (_e1056 - vec2<f32>(-0.36f, 0.3f));
let _e1062 = dot(_e1057, _e1057);
let _e1069 = esAt;
let _e1070 = (_e1069 * 46f);
let _e1073 = floor(_e1070);
param_161 = _e1073;
let _e1074 = hash22_f((&param_161));
param_162 = (_e1073 + vec2<f32>(4f, 4f));
let _e1082 = hash21_f((&param_162));
let _e1087 = ((mix(vec3<f32>(0.16f, 0.21f, 0.3f), vec3<f32>(0.03f, 0.045f, 0.085f), vec3(clamp((_e1026 * 3f), 0f, 1f))) + vec3((0.16f * exp((_e1062 * -9f))))) + vec3((((1f - smoothstep(0.02f, 0.12f, length(((fract(_e1070) - vec2<f32>(0.5f, 0.5f)) - ((_e1074 - vec2<f32>(0.5f, 0.5f)) * 0.6f))))) * step(0.86f, _e1082)) * 0.6f)));
phi_4852_ = _e1087;
if _e493 {
phi_4852_ = mix(_e1087, vec3<f32>(0.86f, 0.87f, 0.82f), vec3(((1f - smoothstep(0.049f, 0.052f, length(_e1057))) * -(_e492))));
}
let _e1096 = phi_4852_;
phi_4867_ = mix(_e1051, _e1096, vec3(_e1054));
}
let _e1100 = phi_4867_;
let _e1102 = given.uTravel;
let _e1105 = ((_e1102 * 0.02f) + (_e507 * 0.004f));
let _e1106 = (*p_5)[0u];
let _e1107 = (*p_5);
param_163 = ((_e1107 * 4f) + vec2<f32>(3f, 3f));
let _e1110 = noise_f((&param_163));
let _e1115 = given.uCue;
let _e1123 = P_3;
param_164 = ((_e1123.xz * 1.1f) + vec2<f32>(-(_e1105), (0.3f * _e1105)));
let _e1130 = noise_f((&param_164));
esCloud = clamp(((0.8f * smoothstep(0.5f, 0.85f, _e1130)) + ((1f - smoothstep(0.18f, 0.62f, abs((((_e1106 + (0.35f * _e1110)) - 0.17f) - mix(1.5f, -1.2f, _e1115))))) * smoothstep(0f, 0.3f, _e1115))), 0f, 1f);
let _e1136 = given.uTone;
let _e1140 = esCloud;
esPen = ((0.0145f * (1.5f - (0.9f * _e1136))) * (1f + (3f * _e1140)));
let _e1146 = given.uOwn[7i];
param_165 = _e1146;
let _e1147 = esP_f((&param_165));
let _e1150 = esPen;
esPen = (_e1150 * (1f + (7f * _e1147)));
let _e1152 = P_3;
param_166 = _e1152;
esShadows_f((&param_166));
if (_e1146 > 0f) {
let _e1156 = esDark;
esDark = (_e1156 * (1f - (0.25f * _e1146)));
}
let _e1158 = (*p_5)[0u];
let _e1161 = (*p_5)[1u];
let _e1169 = given.uLevel;
param_167 = ((_e997 * (((1f + (0.04f * (_e1006 - 0.5f))) + (0.02f * (_e1013 - 0.5f))) + (0.06f * (_e1020 - 0.5f)))) * (0.98f + (0.06f * clamp(((0.5f - (0.5f * _e1158)) + (0.4f * _e1161)), 0f, 1f))));
param_168 = (_e918 * (0.985f + (0.03f * _e1169)));
let _e1173 = esPaint_f((&param_167), (&param_168));
phi_4869_ = _e1173;
if (_e921 > 0f) {
let _e1175 = P_3;
param_169 = ((_e1175.xz * vec2<f32>(1.5f, 2.2f)) + vec2<f32>(5f, 5f));
let _e1179 = fbm_f((&param_169));
if _e463 {
phi_4863_ = smoothstep(0.9f, 1f, _e918);
} else {
phi_4863_ = 1f;
}
let _e1183 = phi_4863_;
let _e1185 = P_3;
let _e1187 = (_e1185.xz * 9f);
let _e1188 = floor(_e1187);
param_170 = _e1188;
let _e1191 = hash22_f((&param_170));
param_171 = _e1188;
let _e1197 = hash21_f((&param_171));
let _e1199 = fract(((_e507 * 0.35f) + _e1197));
let _e1201 = (length(((fract(_e1187) - vec2<f32>(0.5f, 0.5f)) - ((_e1191 - vec2<f32>(0.5f, 0.5f)) * 0.4f))) - (_e1199 * 0.5f));
param_172 = (_e1188 + vec2<f32>(7f, 7f));
let _e1213 = hash21_f((&param_172));
let _e1216 = (*p_5)[1u];
param_173 = _e1054;
let _e1222 = esP_f((&param_173));
let _e1225 = esDark;
phi_4869_ = mix(_e1173, mix((_e1173 * vec3<f32>(0.62f, 0.64f, 0.68f)), ((mix(mix(vec3<f32>(0.86f, 0.88f, 0.84f), vec3<f32>(0.5f, 0.6f, 0.66f), vec3(clamp((0.55f - (0.9f * _e1216)), 0f, 1f))), vec3<f32>(0.14f, 0.18f, 0.26f), vec3(_e1222)) * (1.12f - (0.85f * _e1225))) * (1f + (0.25f * (((sin((_e1201 * 60f)) * exp(-(pow((abs(_e1201) * 12f), 2f)))) * (1f - _e1199)) * step(0.6f, _e1213))))), vec3((0.16f + (0.76f * (smoothstep(0.47f, 0.5f, _e1179) * _e1183))))), vec3(_e921));
}
let _e1240 = phi_4869_;
return mix(_e1100, _e1240, vec3(_e865));
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_174: f32;
var phi_4887_: f32;
let _e421 = given.uStand[0u];
param_174 = _e421;
let _e422 = rot_f((&param_174));
let _e423 = (*p_6);
(*p_6) = (_e422 * _e423);
let _e427 = given.uBend[0u];
if (_e427 > 1.5f) {
let _e429 = (6.2831855f / _e427);
let _e430 = (*p_6);
let _e431 = length(_e430);
if (_e431 > 0.00001f) {
let _e434 = (*p_6)[1u];
let _e436 = (*p_6)[0u];
phi_4887_ = atan2(_e434, _e436);
} else {
phi_4887_ = 0f;
}
let _e439 = phi_4887_;
let _e446 = abs(((_e439 - (floor((_e439 / _e429)) * _e429)) - (3.1415927f / _e427)));
(*p_6) = (vec2<f32>(cos(_e446), sin(_e446)) * _e431);
}
let _e453 = given.uBend[1u];
let _e455 = (*p_6);
let _e456 = (*p_6);
let _e461 = (*p_6);
(*p_6) = (_e461 * max(0.2f, (1f + ((0.55f * _e453) * dot(_e455, _e456)))));
let _e465 = given.uBend[2u];
let _e468 = (*p_6)[1u];
let _e471 = given.uTime;
let _e475 = (*p_6)[1u];
let _e483 = (*p_6)[0u];
let _e488 = (*p_6)[0u];
let _e497 = (*p_6);
(*p_6) = (_e497 + (vec2<f32>((sin(((_e468 * 9f) + (_e471 * 0.53f))) + (0.6f * sin(((_e475 * 21f) - (_e471 * 0.71f))))), (sin(((_e483 * 8f) - (_e471 * 0.47f))) + (0.6f * sin(((_e488 * 19f) + (_e471 * 0.67f)))))) * (0.02f * _e465)));
let _e499 = (*p_6);
let _e502 = given.uStand[3u];
let _e506 = given.uStand;
return ((_e499 / vec2(_e502)) + _e506.yz);
}
fn main_1() {
var param_175: vec2<f32>;
var param_176: vec2<f32>;
var param_177: vec3<f32>;
var param_178: vec2<f32>;
var param_179: vec3<f32>;
var param_180: f32;
var param_181: vec3<f32>;
var param_182: vec2<f32>;
var phi_4779_: vec2<f32>;
var phi_4780_: vec3<f32>;
let _e426 = gl_FragCoord_1[0u];
let _e429 = given.uRes[1u];
let _e431 = gl_FragCoord_1[1u];
let _e433 = gl_FragCoord_1;
let _e438 = vec4<f32>(_e426, (_e429 - _e431), _e433.z, _e433.w).xy;
let _e440 = given.uRes;
let _e444 = ((_e438 - (_e440 * 0.5f)) / vec2(_e429));
let _e446 = given.uSize;
let _e449 = (_e444 / vec2((0.5f + _e446)));
let _e451 = given.uWorld;
let _e452 = (_e451 > 0.5f);
phi_4779_ = _e449;
if _e452 {
param_175 = _e449;
let _e453 = worldStand_f((&param_175));
phi_4779_ = _e453;
}
let _e455 = phi_4779_;
param_176 = _e455;
let _e456 = render_f((&param_176));
let _e457 = max(_e456, vec3<f32>(0f, 0f, 0f));
phi_4780_ = _e457;
if _e452 {
param_177 = _e457;
param_178 = _e444;
let _e458 = worldColour_f((&param_177), (&param_178));
phi_4780_ = _e458;
}
let _e460 = phi_4780_;
param_179 = _e460;
let _e462 = given.uHue;
param_180 = _e462;
let _e463 = hueShift_f((&param_179), (&param_180));
param_181 = _e463;
let _e464 = grade_f((&param_181));
let _e466 = given.uTime;
param_182 = (_e438 + vec2((fract(_e466) * 91.7f)));
let _e471 = hash21_f((&param_182));
let _e476 = clamp((_e464 + vec3(((_e471 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e476.x, _e476.y, _e476.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
