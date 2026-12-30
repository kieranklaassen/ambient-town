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
var<private> drG: bool;
@group(0) @binding(0)
var<storage> given: U;
var<private> drW: f32;
var<private> drH: f32;
var<private> drT: f32;
var<private> drFirst: f32;
var<private> drN: f32;
var<private> drF: f32;
var<private> drRest: f32;
var<private> drLie: f32;
var<private> drRise: f32;
var<private> drNear: f32;
var<private> drStir: f32;
var<private> drCue: f32;
var<private> drKnock: f32;
var<private> drC: f32;
var<private> drS: f32;
var<private> drP: vec3<f32>;
var<private> drA: vec2<f32>;
var<private> drOne: vec4<f32>;
var<private> drTwo: vec4<f32>;
var<private> drSun: vec3<f32>;
var<private> drPx: f32;
var<private> drKey: vec3<f32>;
var<private> drSky: vec3<f32>;
var<private> drSide: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e461 = (*p);
(*p) = fract((_e461 * vec2<f32>(105.354f, 406.228f)));
let _e464 = (*p);
let _e465 = (*p);
let _e468 = (*p);
(*p) = (_e468 + vec2(dot(_e464, (_e465 + vec2<f32>(47.04f, 47.04f)))));
let _e472 = (*p)[0u];
let _e474 = (*p)[1u];
return fract((_e472 * _e474));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e461 = (*c);
let _e469 = (*c)[2u];
let _e473 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e461.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e473)) * _e469);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e463 = (*c_1);
let _e468 = (*c_1);
let _e474 = (*c_1)[2u];
let _e476 = (*c_1)[1u];
let _e479 = mix(vec4<f32>(_e463.z, _e463.y, -1f, 0.6666667f), vec4<f32>(_e468.y, _e468.z, 0f, -0.33333334f), vec4(step(_e474, _e476)));
q = _e479;
let _e482 = (*c_1)[0u];
let _e487 = (*c_1)[0u];
let _e492 = q[0u];
let _e493 = (*c_1)[0u];
r = mix(vec4<f32>(_e479.x, _e479.y, _e479.w, _e482), vec4<f32>(_e487, _e479.y, _e479.z, _e479.x), vec4(step(_e492, _e493)));
let _e498 = r[0u];
let _e500 = r[3u];
let _e502 = r[1u];
let _e504 = (_e498 - min(_e500, _e502));
let _e506 = r[2u];
let _e507 = r[3u];
let _e508 = r[1u];
let _e515 = r[0u];
let _e518 = r[0u];
return vec3<f32>(abs((_e506 + ((_e507 - _e508) / ((6f * _e504) + 0.000001f)))), (_e504 / (_e515 + 0.000001f)), _e518);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6093_: bool;
let _e465 = given.uCalm;
let _e466 = (_e465 <= 0f);
phi_6093_ = _e466;
if _e466 {
let _e468 = given.uPull;
phi_6093_ = (_e468 <= 0f);
}
let _e471 = phi_6093_;
if _e471 {
let _e472 = (*c_2);
return _e472;
}
let _e473 = (*c_2);
param = _e473;
let _e474 = gradeToHsv_f((&param));
h = _e474;
let _e476 = given.uArcMid;
let _e478 = given.uArcWide;
let _e480 = h[0u];
let _e488 = h[1u];
let _e491 = h[2u];
param_1 = vec3<f32>(fract((_e476 + (_e478 * sin((6.2831855f * (_e480 - 0.32f)))))), (_e488 * 0.9f), _e491);
let _e493 = gradeToRgb_f((&param_1));
let _e494 = (*c_2);
let _e496 = given.uPull;
(*c_2) = mix(_e494, _e493, vec3(_e496));
let _e499 = (*c_2);
let _e501 = (*c_2);
(*c_2) = mix(_e501, vec3(dot(_e499, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e465));
let _e505 = min(_e465, 0.5f);
let _e506 = (*c_2);
return ((_e506 * (1f - (0.2f * _e505))) + vec3((0.024f * _e505)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e462 = (*turn);
let _e463 = (_e462 * 6.2831855f);
let _e464 = cos(_e463);
let _e465 = (*c_3);
let _e467 = (*c_3);
let _e472 = (*c_3);
return (((_e465 * _e464) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e467) * sin(_e463))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e472)) * (1f - _e464)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e461 = (*c_4);
return dot(_e461, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_6419_: f32;
var phi_6420_: vec3<f32>;
var phi_6421_: f32;
let _e465 = (*c_5);
let _e469 = given.uTouch[0u];
(*c_5) = (min(_e465, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e469)));
let _e473 = (*c_5);
let _e476 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e473, vec3((1f + (select(1.1f, 0.7f, (_e476 < 0f)) * _e476)))), vec3<f32>(0f, 0f, 0f));
let _e484 = (*c_5);
param_2 = _e484;
let _e485 = worldLight_f((&param_2));
let _e488 = given.uTouch[3u];
phi_6419_ = _e485;
if (_e488 > 0f) {
let _e490 = (*c_5);
(*c_5) = max((_e490 + vec3((_e488 * (1f - (2f * min(_e485, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e498 = (*c_5);
param_3 = _e498;
let _e499 = worldLight_f((&param_3));
phi_6419_ = _e499;
}
let _e501 = phi_6419_;
let _e503 = given.uToned;
if (_e503 > 0f) {
let _e505 = clamp(_e501, 0f, 1f);
if (_e505 < 0.5f) {
let _e509 = given.uTones[0i];
let _e512 = given.uTones[1i];
phi_6420_ = mix(_e509, _e512, vec3(smoothstep(0f, 0.5f, _e505)));
} else {
let _e518 = given.uTones[1i];
let _e521 = given.uTones[2i];
phi_6420_ = mix(_e518, _e521, vec3(smoothstep(0.5f, 1f, _e505)));
}
let _e526 = phi_6420_;
let _e527 = (*c_5);
(*c_5) = mix(_e527, _e526, vec3(_e503));
}
let _e530 = (*c_5);
param_4 = _e530;
let _e531 = worldLight_f((&param_4));
let _e533 = (*c_5);
let _e536 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e531), _e533, vec3((1f + (select(1.2f, 1f, (_e536 < 0f)) * _e536)))), vec3<f32>(0f, 0f, 0f));
let _e546 = given.uMist[3u];
if (_e546 > 0f) {
let _e549 = (*p_1)[1u];
let _e551 = clamp((0.5f + _e549), 0f, 1f);
let _e553 = given.uMistFrom;
if (_e553 < 0f) {
phi_6421_ = mix(1f, (1f - _e551), -(_e553));
} else {
phi_6421_ = mix(1f, _e551, _e553);
}
let _e560 = phi_6421_;
let _e561 = (*c_5);
let _e563 = given.uMist;
(*c_5) = mix(_e561, _e563.xyz, vec3(clamp((_e546 * mix(1f, (1.4f * _e560), abs(_e553))), 0f, 1f)));
}
let _e572 = (*c_5);
let _e574 = given.uEdge;
let _e575 = (*p_1);
return (_e572 * (1f - (_e574 * smoothstep(0.3f, 1.05f, length((_e575 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e461 = (*light);
(*light) = max(_e461, vec3<f32>(0f, 0f, 0f));
let _e463 = (*light);
let _e464 = (*light);
let _e468 = (*light);
(*light) = ((_e463 * (vec3<f32>(1f, 1f, 1f) + (_e464 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e468));
let _e471 = (*light);
return pow(_e471, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn drIn_f(d: ptr<function, f32>, e: ptr<function, f32>) -> f32 {
let _e462 = (*d);
let _e463 = (*e);
return clamp((0.5f - (_e462 / max(_e463, 0.00001f))), 0f, 1f);
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e461 = (*n);
return fract((sin((_e461 * 127.1f)) * 43758.547f));
}
fn drStones_f(w: ptr<function, vec2<f32>>, top: ptr<function, f32>, e_1: ptr<function, f32>, nz: ptr<function, vec3<f32>>) -> vec3<f32> {
var q_1: vec2<f32>;
var param_5: f32;
var param_6: f32;
var param_7: vec2<f32>;
var g: vec2<f32>;
var n_1: vec3<f32>;
var param_8: f32;
var param_9: f32;
var phi_6326_: f32;
var phi_6327_: f32;
var phi_6328_: f32;
var phi_6329_: f32;
let _e474 = given.uOwn[4i];
let _e475 = clamp(_e474, 0f, 1f);
let _e477 = clamp(-(_e474), 0f, 1f);
let _e478 = (*top);
let _e480 = (*w)[1u];
let _e481 = (_e478 - _e480);
let _e482 = step(_e481, 0.17f);
let _e483 = max(_e475, _e482);
let _e484 = (*w);
let _e485 = (1f - _e475);
let _e488 = (*nz)[0u];
q_1 = (_e484 + (vec2<f32>(1f, -0.8f) * ((0.1f * _e485) * (_e488 - 0.5f))));
let _e493 = mix(0.42f, 0.25f, _e475);
let _e494 = (_e482 > 0.5f);
if _e494 {
phi_6326_ = 90f;
} else {
let _e496 = q_1[1u];
phi_6326_ = floor((_e496 / _e493));
}
let _e500 = phi_6326_;
if _e494 {
phi_6327_ = 1.38f;
} else {
param_5 = (_e500 + 70f);
let _e502 = hash11_f((&param_5));
phi_6327_ = mix((0.65f + (0.5f * _e502)), 0.72f, _e475);
}
let _e507 = phi_6327_;
let _e509 = q_1[0u];
if _e494 {
phi_6328_ = 0.15f;
} else {
param_6 = (_e500 + 12f);
let _e518 = hash11_f((&param_6));
phi_6328_ = (((_e500 - (floor((_e500 / 2f)) * 2f)) * 0.5f) + ((_e485 * 0.4f) * _e518));
}
let _e522 = phi_6328_;
let _e523 = ((_e509 / _e507) + _e522);
param_7 = vec2<f32>((floor(_e523) + 31f), (_e500 + 57f));
let _e528 = hash21_f((&param_7));
let _e533 = (vec2<f32>(_e507, select(_e493, 0.17f, _e494)) * 0.5f);
if _e494 {
phi_6329_ = (0.085f - _e481);
} else {
let _e539 = q_1[1u];
phi_6329_ = ((((_e539 / _e493) - _e500) - 0.5f) * _e493);
}
let _e545 = phi_6329_;
let _e546 = vec2<f32>(((fract(_e523) - 0.5f) * _e507), _e545);
let _e547 = abs(_e546);
let _e551 = ((_e547 - _e533) + vec2(mix(0.1f, 0.03f, _e483)));
g = _e551;
let _e555 = g[0u];
let _e557 = g[1u];
let _e566 = (*nz)[1u];
let _e570 = vec3(fract((_e528 * 37.1f)));
let _e584 = (*nz)[1u];
let _e592 = given.uKind[2i];
let _e594 = given.uTexture;
let _e603 = (*nz)[0u];
let _e605 = (*nz)[1u];
let _e614 = (*nz)[2u];
let _e619 = (*nz)[1u];
let _e622 = (*nz)[2u];
let _e628 = given.uOwn[2i];
let _e631 = (*nz)[0u];
let _e646 = (*nz);
let _e650 = (((sign(_e546) * smoothstep((_e533 - vec2<f32>(0.16f, 0.16f)), _e533, _e547)) * mix(0.8f, 0.3f, _e483)) + ((_e646.yz - vec2<f32>(0.5f, 0.5f)) * 0.35f));
let _e654 = normalize(vec3<f32>(_e650.x, _e650.y, -1f));
n_1 = _e654;
let _e660 = (1f - ((0.75f * (1f - smoothstep(0.17f, 0.45f, _e481))) * (1f - _e482)));
let _e661 = drKey;
let _e662 = drSun;
let _e667 = drSky;
let _e669 = n_1[1u];
let _e681 = drSky;
let _e682 = drKey;
let _e686 = (*e_1);
param_8 = (((length(max(_e551, vec2<f32>(0f, 0f))) + min(max(_e555, _e557), 0f)) - mix(0.085f, 0.015f, _e483)) + ((0.05f * (1f - _e483)) * (_e566 - 0.5f)));
param_9 = (_e686 + 0.02f);
let _e688 = drIn_f((&param_8), (&param_9));
return mix((mix(vec3<f32>(0.03f, 0.035f, 0.02f), vec3<f32>(0.2f, 0.18f, 0.15f), vec3((_e475 + (_e477 * 0.5f)))) * (_e681 + (_e682 * 0.2f))), (mix((mix(mix(mix((mix(vec3<f32>(0.27f, 0.25f, 0.22f), vec3<f32>(0.55f, 0.46f, 0.33f), _e570) * (0.75f + (0.5f * _e528))), (mix(vec3<f32>(0.42f, 0.14f, 0.08f), vec3<f32>(0.6f, 0.26f, 0.14f), _e570) * (0.85f + (0.3f * _e528))), vec3((_e475 * (1f - (_e482 * 0.7f))))), vec3<f32>(0.74f, 0.72f, 0.66f), vec3((_e477 * smoothstep(0.1f, 0.4f, (_e584 + 0.25f))))), mix(vec3<f32>(0.6f, 0.6f, 0.44f), _e592, vec3((0.45f * _e594))), vec3((((clamp((0.55f + (0.4f * _e594)), 0f, 1f) * (1f - _e477)) * smoothstep(0.55f, 0.75f, ((0.5f * (_e603 + _e605)) + (0.12f * _e594)))) * smoothstep(0.15f, 0.85f, _e614)))) * ((0.68f + (0.34f * _e619)) + (0.3f * _e622))), vec3<f32>(0.82f, 0.85f, 0.92f), vec3((clamp(-(_e628), 0f, 1f) * (1f - smoothstep(0.06f, 0.12f, (_e481 + (0.12f * (_e631 - 0.5f)))))))) * (((_e661 * smoothstep(-0.05f, 0.9f, dot(_e654, _e662))) * _e660) + ((_e667 * (0.6f + (0.5f * _e669))) * mix(1f, _e660, 0.5f)))), vec3(_e688));
}
fn drBase_f(i: ptr<function, f32>) -> f32 {
var phi_6267_: f32;
let _e461 = drG;
if !(_e461) {
return 0f;
}
let _e463 = (*i);
let _e465 = (*i);
let _e468 = (*i);
let _e471 = (*i);
let _e474 = (*i);
let _e477 = (0.4f * ((((step(-9.5f, _e463) + step(-6.5f, _e465)) + step(-3.5f, _e468)) - step(5.5f, _e471)) - step(7.5f, _e474)));
let _e480 = given.uOwn[6i];
if (_e480 == 0f) {
phi_6267_ = _e477;
} else {
phi_6267_ = (1.2f - ((1f + (select(1f, 0.75f, (_e480 > 0f)) * _e480)) * (1.2f - _e477)));
}
let _e490 = phi_6267_;
return _e490;
}
fn drBack_f(i_1: ptr<function, f32>) -> f32 {
let _e461 = drN;
let _e462 = drF;
let _e463 = (*i_1);
let _e464 = drFirst;
let _e466 = drN;
return (_e461 * fract((_e462 - ((_e463 - _e464) / _e466))));
}
fn drLit_f(w_1: ptr<function, vec3<f32>>, px: ptr<function, f32>) -> f32 {
var param_10: f32;
var param_11: f32;
var param_12: f32;
var param_13: f32;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var phi_1705_: bool;
let _e470 = drG;
phi_1705_ = _e470;
if !(_e470) {
let _e474 = given.uOwn[5i];
phi_1705_ = (_e474 >= 1f);
}
let _e477 = phi_1705_;
if _e477 {
return 1f;
}
let _e479 = (*w_1)[0u];
let _e482 = drSun[0u];
let _e485 = ((_e479 + 15f) / max(-(_e482), 0.1f));
let _e487 = (*w_1)[1u];
let _e489 = drSun[1u];
let _e491 = (_e487 + (_e485 * _e489));
let _e493 = (*w_1)[2u];
let _e495 = drSun[2u];
let _e498 = (*px);
let _e500 = (_e498 + (0.012f * _e485));
let _e505 = abs((fract((((_e493 + (_e485 * _e495)) * 0.116279066f) + 0.12f)) - 0.5f));
let _e521 = given.uOwn[5i];
let _e522 = max(_e521, 0f);
param_10 = ((_e505 * 8.6f) - 3.15f);
param_11 = _e500;
let _e525 = drIn_f((&param_10), (&param_11));
param_12 = ((abs((fract(((_e505 * 4.0952387f) + 0.5f)) - 0.5f)) * 2.1f) - 0.1f);
param_13 = _e500;
let _e528 = drIn_f((&param_12), (&param_13));
param_14 = ((abs((fract(((_e491 * 0.3125f) + 0.2f)) - 0.5f)) * 3.2f) - 0.1f);
param_15 = _e500;
let _e533 = drIn_f((&param_14), (&param_15));
param_16 = (1.6f - _e491);
param_17 = _e500;
let _e538 = drIn_f((&param_16), (&param_17));
return (_e522 + (((((1f - _e522) * _e525) * (1f - (0.85f * _e528))) * (1f - (0.85f * _e533))) * _e538));
}
fn drBox_f(o: ptr<function, vec3<f32>>, d_1: ptr<function, vec3<f32>>, h_1: ptr<function, vec3<f32>>, px_1: ptr<function, f32>, foc: ptr<function, f32>, t: ptr<function, f32>) -> f32 {
var a: vec3<f32>;
var b: vec3<f32>;
var am: vec3<f32>;
var phi_1048_: bool;
var phi_6277_: f32;
var phi_6278_: f32;
var phi_6279_: f32;
var phi_6280_: f32;
var phi_6281_: f32;
let _e469 = (*d_1);
let _e474 = (*d_1);
(*d_1) = (_e474 + (((step(vec3<f32>(0f, 0f, 0f), _e469) * 2f) - vec3<f32>(1f, 1f, 1f)) * 0.00001f));
let _e476 = (*d_1);
let _e477 = (vec3<f32>(1f, 1f, 1f) / _e476);
let _e478 = (*o);
let _e480 = (-(_e478) * _e477);
let _e481 = abs(_e477);
let _e482 = (*h_1);
let _e483 = (_e481 * _e482);
a = (_e480 - _e483);
b = (_e480 + _e483);
am = _e481;
let _e487 = a[0u];
let _e489 = a[1u];
let _e491 = a[2u];
(*t) = max(_e487, max(_e489, _e491));
let _e495 = b[0u];
let _e497 = b[1u];
let _e499 = b[2u];
let _e501 = min(_e495, min(_e497, _e499));
let _e502 = (_e501 < 0f);
phi_1048_ = _e502;
if !(_e502) {
let _e504 = (*t);
phi_1048_ = ((_e501 - _e504) < -0.5f);
}
let _e508 = phi_1048_;
if _e508 {
return 0f;
}
let _e509 = (*t);
let _e510 = (*t);
let _e511 = a[0u];
if (_e510 == _e511) {
let _e514 = am[0u];
phi_6278_ = _e514;
} else {
let _e515 = (*t);
let _e516 = a[1u];
if (_e515 == _e516) {
let _e519 = am[1u];
phi_6277_ = _e519;
} else {
let _e521 = am[2u];
phi_6277_ = _e521;
}
let _e523 = phi_6277_;
phi_6278_ = _e523;
}
let _e525 = phi_6278_;
let _e526 = (_e509 * _e525);
let _e527 = b[0u];
if (_e501 == _e527) {
let _e530 = am[0u];
phi_6280_ = _e530;
} else {
let _e531 = b[1u];
if (_e501 == _e531) {
let _e534 = am[1u];
phi_6279_ = _e534;
} else {
let _e536 = am[2u];
phi_6279_ = _e536;
}
let _e538 = phi_6279_;
phi_6280_ = _e538;
}
let _e540 = phi_6280_;
let _e541 = (_e501 * _e540);
let _e542 = (*px_1);
let _e543 = (*foc);
let _e544 = (*t);
let _e556 = (*t);
if (_e556 < 0f) {
phi_6281_ = 0f;
} else {
let _e558 = (*t);
phi_6281_ = clamp((0.5f + ((_e501 - _e558) / max(((_e542 + (_e543 * max(((5f / max(_e544, 0.5f)) - 1f), 0f))) * sqrt(((_e526 * _e526) + (_e541 * _e541)))), 0.00001f))), 0f, 1f);
}
let _e565 = phi_6281_;
return _e565;
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_18: vec2<f32>;
var param_19: vec2<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
let _e466 = (*p_2);
let _e467 = floor(_e466);
let _e468 = (*p_2);
let _e469 = fract(_e468);
f = ((_e469 * _e469) * (vec2<f32>(3f, 3f) - (_e469 * 2f)));
param_18 = _e467;
let _e474 = hash21_f((&param_18));
param_19 = (_e467 + vec2<f32>(1f, 0f));
let _e476 = hash21_f((&param_19));
let _e478 = f[0u];
param_20 = (_e467 + vec2<f32>(0f, 1f));
let _e481 = hash21_f((&param_20));
param_21 = (_e467 + vec2<f32>(1f, 1f));
let _e483 = hash21_f((&param_21));
let _e484 = f[0u];
let _e487 = f[1u];
return mix(mix(_e474, _e476, _e478), mix(_e481, _e483, _e484), _e487);
}
fn drOut_f(v: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e461 = drC;
let _e463 = (*v)[2u];
let _e465 = drS;
let _e467 = (*v)[1u];
let _e469 = ((_e461 * _e463) + (_e465 * _e467));
let _e471 = (*v)[0u];
let _e473 = drA[1u];
let _e476 = drA[0u];
let _e479 = drC;
let _e480 = (*v)[1u];
let _e482 = drS;
let _e483 = (*v)[2u];
let _e486 = drA[1u];
let _e488 = (*v)[0u];
let _e489 = drA[0u];
return vec3<f32>(((_e471 * _e473) + (_e469 * _e476)), ((_e479 * _e480) - (_e482 * _e483)), ((_e469 * _e486) - (_e488 * _e489)));
}
fn drInto_f(v_1: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e461 = (*v_1);
let _e463 = drA;
let _e464 = dot(_e461.xz, _e463);
let _e466 = (*v_1)[0u];
let _e468 = drA[1u];
let _e471 = (*v_1)[2u];
let _e473 = drA[0u];
let _e476 = drC;
let _e478 = (*v_1)[1u];
let _e480 = drS;
let _e483 = drC;
let _e485 = drS;
let _e486 = (*v_1)[1u];
return vec3<f32>(((_e466 * _e468) - (_e471 * _e473)), ((_e476 * _e478) + (_e480 * _e464)), ((_e483 * _e464) - (_e485 * _e486)));
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e461 = (*a_1);
let _e462 = cos(_e461);
let _e463 = (*a_1);
let _e464 = sin(_e463);
return mat2x2<f32>(vec2<f32>(_e462, -(_e464)), vec2<f32>(_e464, _e462));
}
fn drGap_f() -> f32 {
var phi_455_: bool;
var phi_6268_: f32;
let _e460 = drG;
phi_455_ = _e460;
if !(_e460) {
let _e464 = given.uOwn[6i];
phi_455_ = (_e464 >= 0f);
}
let _e467 = phi_455_;
if _e467 {
phi_6268_ = 0.46f;
} else {
let _e470 = given.uOwn[6i];
phi_6268_ = (0.46f * (1f + (0.9f * max(-(_e470), 0f))));
}
let _e477 = phi_6268_;
return _e477;
}
fn drLean_f(i_2: ptr<function, f32>) -> f32 {
var param_22: f32;
var param_23: f32;
var param_24: f32;
var param_25: f32;
var param_26: f32;
var phi_6276_: f32;
var phi_6275_: f32;
var phi_6274_: f32;
var phi_6273_: f32;
let _e466 = (*i_2);
param_22 = _e466;
let _e467 = drBack_f((&param_22));
let _e468 = drRest;
let _e469 = drG;
phi_6273_ = _e468;
if _e469 {
let _e470 = (*i_2);
param_23 = (_e470 + 1f);
let _e472 = drBase_f((&param_23));
let _e473 = (*i_2);
param_24 = _e473;
let _e474 = drBase_f((&param_24));
let _e475 = (_e472 - _e474);
let _e476 = (*i_2);
param_25 = (_e476 + 2f);
let _e478 = drBase_f((&param_25));
let _e479 = (*i_2);
param_26 = _e479;
let _e480 = drBase_f((&param_26));
if (_e475 > 0.1f) {
phi_6274_ = 0.5f;
} else {
if ((_e478 - _e480) > 0.1f) {
phi_6275_ = 0.85f;
} else {
phi_6276_ = _e468;
if (_e475 < -0.1f) {
phi_6276_ = 1.4f;
}
let _e486 = phi_6276_;
phi_6275_ = _e486;
}
let _e488 = phi_6275_;
phi_6274_ = _e488;
}
let _e490 = phi_6274_;
phi_6273_ = _e490;
}
let _e492 = phi_6273_;
let _e494 = min((_e467 * 0.15873015f), 1f);
let _e499 = drLie;
let _e500 = drLie;
let _e501 = drRise;
let _e505 = ((_e494 * (1.5f - ((0.5f * _e494) * _e494))) * (1f - smoothstep(_e499, (_e500 + _e501), _e467)));
let _e506 = (*i_2);
let _e507 = drNear;
let _e508 = (_e506 - _e507);
let _e509 = drStir;
let _e511 = given.uTime;
let _e513 = (*i_2);
let _e518 = drCue;
let _e519 = (*i_2);
let _e524 = drKnock;
return ((_e492 * _e505) + ((((_e509 * sin(((1.3f * _e511) + (_e513 * 1.7f)))) + (_e518 * sin((_e519 * 0.55f)))) + (_e524 * max(0f, (1f - ((0.3f * _e508) * _e508))))) * (1f - _e505)));
}
fn drStand_f(i_3: ptr<function, f32>) {
var param_27: f32;
var param_28: f32;
var p_3: vec2<f32>;
var param_29: f32;
let _e465 = (*i_3);
param_27 = _e465;
let _e466 = drLean_f((&param_27));
drC = cos(_e466);
drS = sin(_e466);
let _e469 = drG;
if _e469 {
let _e470 = (*i_3);
let _e472 = (*i_3);
param_28 = _e472;
let _e473 = drBase_f((&param_28));
drP = vec3<f32>((_e470 * 0.46f), _e473, 0f);
drA = vec2<f32>(1f, 0f);
return;
}
let _e475 = (*i_3);
let _e476 = drGap_f();
let _e478 = ((_e475 * _e476) * 0.5714286f);
let _e479 = abs(_e478);
let _e482 = given.uOwn[6i];
if (_e482 > 0f) {
let _e484 = max(_e482, 0f);
let _e485 = (2.3f * _e484);
let _e496 = min(floor(((sqrt((((_e484 * 9.2f) * _e485) + (6.2831855f * (_e485 + _e479)))) - (_e484 * 4.6f)) * 0.31830987f)), 4f);
let _e503 = ((_e479 - ((1.5707964f * _e496) * _e496)) - (_e485 * ((2f * _e496) + 1f)));
let _e509 = select(1f, -1f, ((_e496 - (floor((_e496 / 2f)) * 2f)) > 0.5f));
if ((_e503 < 0f) || (_e496 > 3.5f)) {
p_3 = (vec2<f32>(-(_e496), (_e485 + _e503)) * _e509);
drA = (vec2<f32>(0f, 1f) * _e509);
} else {
let _e518 = (_e496 + 0.5f);
let _e519 = (_e503 / _e518);
let _e520 = cos(_e519);
let _e523 = sin(_e519);
p_3 = (vec2<f32>((0.5f - (_e518 * _e520)), (_e485 + (_e518 * _e523))) * _e509);
drA = (vec2<f32>(_e523, _e520) * _e509);
}
param_29 = (-1.5707964f * _e482);
let _e531 = rot_f((&param_29));
let _e532 = p_3;
p_3 = ((_e531 * _e532) * select(1.75f, -1.75f, (_e478 < 0f)));
let _e537 = drA;
drA = (_e531 * _e537);
let _e540 = p_3[0u];
let _e542 = p_3[1u];
drP = vec3<f32>(_e540, 0f, _e542);
return;
}
if (_e479 > 25.132742f) {
p_3 = vec2<f32>(-4f, (_e479 - 25.132742f));
drA = vec2<f32>(0f, 1f);
} else {
let _e550 = floor(sqrt((_e479 * 0.63661975f)));
let _e554 = (_e550 + 0.5f);
let _e555 = ((_e479 - ((1.5707964f * _e550) * _e550)) / _e554);
let _e561 = select(1f, -1f, ((_e550 - (floor((_e550 / 2f)) * 2f)) > 0.5f));
let _e562 = cos(_e555);
let _e565 = sin(_e555);
p_3 = (vec2<f32>((0.5f - (_e554 * _e562)), (_e554 * _e565)) * _e561);
drA = (vec2<f32>(_e565, _e562) * _e561);
}
let _e573 = p_3;
p_3 = (_e573 * select(1.75f, -1.75f, (_e478 < 0f)));
let _e576 = p_3[0u];
let _e578 = p_3[1u];
drP = vec3<f32>(_e576, 0f, _e578);
return;
}
fn drSize_f(i_4: ptr<function, f32>) -> vec3<f32> {
var param_30: f32;
var param_31: f32;
var param_32: f32;
var phi_6271_: vec3<f32>;
var phi_6269_: f32;
var phi_6272_: vec3<f32>;
let _e464 = drW;
let _e466 = drH;
let _e468 = drT;
let _e470 = vec3<f32>((0.5f * _e464), (0.5f * _e466), (0.5f * _e468));
let _e473 = given.uOwn[7i];
phi_6271_ = _e470;
if (_e473 > 0f) {
let _e475 = (*i_4);
param_30 = (_e475 + 170f);
let _e477 = hash11_f((&param_30));
let _e480 = (*i_4);
param_31 = (_e480 + 41f);
let _e482 = hash11_f((&param_31));
let _e485 = (*i_4);
param_32 = (_e485 + 93f);
let _e487 = hash11_f((&param_32));
phi_6271_ = (_e470 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>((0.75f + (0.45f * _e477)), (0.42f + (0.75f * _e482)), (0.8f + (0.5f * _e487))), vec3(_e473)));
}
let _e495 = phi_6271_;
phi_6272_ = _e495;
if (_e473 < 0f) {
let _e497 = drG;
if _e497 {
let _e498 = (*i_4);
let _e499 = drFirst;
let _e501 = drN;
phi_6269_ = ((_e498 - _e499) / _e501);
} else {
let _e503 = (*i_4);
let _e506 = drN;
phi_6269_ = (1f - ((abs(_e503) * 0.0076923077f) * min(1f, (252f / _e506))));
}
let _e512 = phi_6269_;
phi_6272_ = (_e495 * mix(1f, mix(0.34f, 1.25f, _e512), -(_e473)));
}
let _e518 = phi_6272_;
return _e518;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_308_: bool;
var phi_315_: bool;
var phi_322_: bool;
let _e462 = (*uv)[0u];
let _e463 = (_e462 < 0f);
phi_308_ = _e463;
if !(_e463) {
let _e465 = (*uv)[0u];
phi_308_ = (_e465 > 1f);
}
let _e468 = phi_308_;
phi_315_ = _e468;
if !(_e468) {
let _e471 = (*uv)[1u];
phi_315_ = (_e471 < 0f);
}
let _e474 = phi_315_;
phi_322_ = _e474;
if !(_e474) {
let _e477 = (*uv)[1u];
phi_322_ = (_e477 > 1f);
}
let _e480 = phi_322_;
if _e480 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e481 = (*uv);
let _e482 = textureSample(uMapT, uMapS, _e481);
return _e482;
}
fn drGrey_f(c_6: ptr<function, vec3<f32>>) -> f32 {
let _e461 = (*c_6);
return dot(_e461, vec3<f32>(0.3f, 0.59f, 0.11f));
}
fn drPaintOf_f(i_5: ptr<function, f32>) -> vec3<f32> {
var set_: array<vec3<f32>, 5>;
var lv: array<f32, 5>;
var param_33: vec3<f32>;
var param_34: vec3<f32>;
var m: vec4<f32>;
var param_35: vec2<f32>;
var phi_6307_: i32;
var phi_6308_: vec3<f32>;
let _e467 = (*i_5);
let _e468 = drFirst;
let _e470 = drN;
let _e471 = ((_e467 - _e468) / _e470);
let _e473 = floor((_e471 * 5f));
let _e474 = (*i_5);
set_ = array<vec3<f32>, 5>(vec3<f32>(0.06f, 0.16f, 0.3f), vec3<f32>(0.74f, 0.16f, 0.08f), vec3<f32>(0.82f, 0.76f, 0.6f), vec3<f32>(0.08f, 0.34f, 0.28f), vec3<f32>(0.87f, 0.54f, 0.09f));
let _e480 = given.uDrone;
let _e482 = given.uPad;
let _e484 = given.uTexture;
let _e486 = given.uPhrase;
let _e488 = given.uHits;
lv = array<f32, 5>(_e480, _e482, _e484, _e486, _e488);
let _e494 = i32((_e473 - (floor((_e473 / 5f)) * 5f)));
if (fract(((_e474 * 0.618f) + (0.13f * _e473))) < 0.58f) {
phi_6307_ = _e494;
} else {
let _e497 = (*i_5);
let _e502 = ((_e473 + 2f) + floor((fract((_e497 * 0.382f)) * 3f)));
phi_6307_ = i32((_e502 - (floor((_e502 / 5f)) * 5f)));
}
let _e509 = phi_6307_;
let _e511 = set_[_e509];
let _e512 = drG;
let _e518 = given.uKind[_e494];
let _e521 = given.uOwn[2i];
let _e527 = (*i_5);
param_33 = _e518;
let _e537 = drGrey_f((&param_33));
let _e540 = max(mix(vec3(_e537), _e518, vec3<f32>(1.5f, 1.5f, 1.5f)), vec3<f32>(0f, 0f, 0f));
param_34 = _e540;
let _e541 = drGrey_f((&param_34));
let _e547 = lv[_e494];
let _e549 = given.uEnergy;
let _e550 = (0.5f * _e549);
let _e556 = (*i_5);
param_35 = vec2<f32>(_e471, (0.12f + (0.76f * fract((_e556 * 0.41f)))));
let _e562 = piece_f((&param_35));
m = _e562;
let _e565 = m[0u];
let _e567 = m[1u];
let _e569 = m[2u];
let _e577 = m[3u];
let _e582 = mix(mix(mix(mix(mix(_e511, vec3<f32>(0.5f, 0.46f, 0.4f), vec3(select(0f, 0.2f, _e512))), vec3<f32>(0.8f, 0.77f, 0.7f), vec3((0.88f * clamp(-(_e521), 0f, 1f)))), select(vec3<f32>(0.55f, 0.03f, 0.03f), vec3<f32>(0.86f, 0.6f, 0.14f), vec3((fract((_e527 * 0.2f)) < 0.15f))), vec3((0.9f * clamp(_e521, 0f, 1f)))), min((_e540 * (0.28f / max(_e541, 0.06f))), vec3<f32>(0.9f, 0.9f, 0.9f)), vec3((0.12f + (_e547 * (0.3f + _e550))))), ((_e562.xyz / vec3(max(max(_e565, max(_e567, _e569)), 0.05f))) * 0.6f), vec3((0.4f * clamp((_e577 * 1.3f), 0f, 1f))));
let _e585 = given.uOwn[5i];
let _e589 = given.uOwn[6i];
let _e594 = given.uOwn[7i];
let _e596 = max(max(abs(_e585), abs(_e589)), abs(_e594));
phi_6308_ = _e582;
if (_e596 > 0f) {
let _e600 = given.uKind[_e509];
let _e603 = lv[_e509];
phi_6308_ = mix(_e582, ((_e600 * _e600) * (0.9f + (_e550 * _e603))), vec3((0.85f * _e596)));
}
let _e611 = phi_6308_;
let _e612 = (*i_5);
return (_e611 * (0.88f + (0.24f * fract((_e612 * 0.773f)))));
}
fn drSlab_f(hit: ptr<function, vec4<f32>>, ro: ptr<function, vec3<f32>>, rd: ptr<function, vec3<f32>>) -> vec3<f32> {
var w_2: vec3<f32>;
var param_36: f32;
var h_2: vec3<f32>;
var param_37: f32;
var param_38: f32;
var q_2: vec3<f32>;
var param_39: vec3<f32>;
var on: vec3<f32>;
var n_2: vec3<f32>;
var param_40: vec3<f32>;
var param_41: vec2<f32>;
var param_42: f32;
var hm: vec3<f32>;
var param_43: f32;
var param_44: vec3<f32>;
var param_45: vec3<f32>;
var param_46: vec3<f32>;
var param_47: vec3<f32>;
var param_48: vec3<f32>;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var param_52: vec3<f32>;
var param_53: f32;
var phi_6314_: f32;
var phi_6309_: i32;
var phi_6310_: f32;
var phi_6311_: f32;
var phi_2244_: bool;
var local: f32;
var local_1: f32;
let _e488 = (*hit)[2u];
let _e489 = (*ro);
let _e490 = (*rd);
let _e492 = (*hit)[0u];
let _e494 = (_e489 + (_e490 * _e492));
w_2 = _e494;
param_36 = _e488;
let _e495 = drPaintOf_f((&param_36));
param_37 = _e488;
let _e496 = drSize_f((&param_37));
h_2 = _e496;
param_38 = _e488;
drStand_f((&param_38));
let _e497 = drP;
param_39 = (_e494 - _e497);
let _e499 = drInto_f((&param_39));
let _e501 = h_2[1u];
let _e503 = h_2[2u];
let _e508 = clamp((_e499 - vec3<f32>(0f, _e501, -(_e503))), -(_e496), _e496);
q_2 = _e508;
let _e509 = drPx;
let _e510 = (*hit)[0u];
let _e517 = smoothstep((_e496 - vec3(max(0.022f, ((_e509 * _e510) * 1.2f)))), _e496, abs(_e508));
on = _e517;
param_40 = normalize(((_e517 * ((step(vec3<f32>(0f, 0f, 0f), _e508) * 2f) - vec3<f32>(1f, 1f, 1f))) + vec3<f32>(0f, 0.0001f, 0f)));
let _e524 = drOut_f((&param_40));
n_2 = _e524;
let _e526 = on[0u];
let _e528 = on[1u];
let _e531 = on[2u];
let _e535 = drP[1u];
let _e537 = q_2[0u];
let _e542 = q_2[1u];
let _e545 = q_2[2u];
param_41 = vec2<f32>(((_e537 * 9f) + (_e488 * 3.1f)), ((_e542 * 2.5f) + (_e545 * 8f)));
let _e549 = noise_f((&param_41));
let _e553 = drG;
let _e561 = mix((_e495 * (0.88f + (0.24f * _e549))), select(vec3<f32>(0.72f, 0.56f, 0.36f), vec3<f32>(0.62f, 0.58f, 0.5f), vec3(_e553)), vec3(((0.6f * clamp((((_e526 + _e528) + _e531) - 1f), 0f, 1f)) * smoothstep(0.35f, 0.75f, _e549))));
let _e562 = drS;
let _e563 = drA;
let _e564 = drSun;
let _e568 = select(-1f, 1f, (dot(_e563, _e564.xz) > 0f));
let _e569 = drSun;
let _e570 = dot(_e524, _e569);
phi_6314_ = 1f;
phi_6309_ = 0i;
loop {
let _e572 = phi_6314_;
let _e574 = phi_6309_;
local = _e572;
if (_e574 < 2i) {
if (_e574 == 0i) {
phi_6311_ = _e568;
} else {
if (_e562 > 0.5f) {
phi_6310_ = -1f;
} else {
phi_6310_ = (2f * _e568);
}
let _e580 = phi_6310_;
phi_6311_ = _e580;
}
let _e582 = phi_6311_;
let _e583 = (_e488 + _e582);
let _e584 = drFirst;
let _e585 = (_e583 < _e584);
phi_2244_ = _e585;
if !(_e585) {
let _e587 = drFirst;
let _e588 = drN;
phi_2244_ = (_e583 > ((_e587 + _e588) - 1f));
}
let _e593 = phi_2244_;
if (_e593 || (_e570 < 0f)) {
break;
}
param_42 = _e583;
drStand_f((&param_42));
param_43 = _e583;
let _e596 = drSize_f((&param_43));
hm = _e596;
let _e599 = drP;
param_44 = ((_e494 + (_e524 * 0.012f)) - _e599);
let _e601 = drInto_f((&param_44));
let _e603 = hm[1u];
let _e605 = hm[2u];
let _e609 = drSun;
param_45 = _e609;
let _e610 = drInto_f((&param_45));
param_46 = (_e601 - vec3<f32>(0f, _e603, -(_e605)));
param_47 = _e610;
param_48 = _e596;
param_49 = 0.05f;
param_50 = 0f;
let _e611 = drBox_f((&param_46), (&param_47), (&param_48), (&param_49), (&param_50), (&param_51));
local_1 = (_e572 * (1f - _e611));
continue;
} else {
break;
}
continuing {
let _e720 = local_1;
phi_6314_ = _e720;
phi_6309_ = (_e574 + 1i);
}
}
let _e616 = w_2[1u];
let _e618 = drH;
let _e620 = clamp(((_e616 - _e535) / _e618), 0f, 1f);
let _e623 = (0.45f + (0.55f * smoothstep(0f, 0.7f, _e620)));
let _e624 = drFirst;
let _e626 = drN;
let _e628 = drNear;
let _e630 = drG;
let _e633 = given.uHits;
let _e636 = ((_e488 - _e628) - (select(12f, 5f, _e630) * (1f - _e633)));
param_52 = _e494;
param_53 = 0.02f;
let _e637 = drLit_f((&param_52), (&param_53));
let _e639 = local;
let _e640 = (_e637 * _e639);
let _e641 = drKey;
let _e645 = drSky;
let _e648 = n_2[1u];
let _e653 = drSide;
let _e655 = n_2[1u];
let _e663 = drKey;
let _e665 = (*rd);
let _e667 = drSun;
let _e673 = drSky;
let _e675 = (*rd);
let _e685 = given.uCue;
let _e690 = fract(((((_e488 - _e624) / _e626) - (1.3f * (1f - _e685))) + 0.5f));
let _e696 = drG;
let _e709 = given.uKeys;
return (((_e561 * ((((_e641 * _e640) * smoothstep(0f, 0.9f, _e570)) + ((_e645 * _e623) * (0.62f + (0.38f * _e648)))) + (((_e653 * _e623) * (0.5f - (0.5f * _e655))) * (1.2f - _e620)))) + ((((_e663 * 0.12f) * pow(clamp(dot(reflect(_e665, _e524), _e667), 0f, 1f), 14f)) * _e640) + ((_e673 * 0.1f) * pow((1f - clamp(-(dot(_e675, _e524)), 0f, 1f)), 4f)))) + ((_e561 + vec3<f32>(0.1f, 0.1f, 0.1f)) * ((((1.1f * _e633) * exp(((-(_e636) * _e636) * select(0.06f, 0.12f, _e696)))) + ((0.9f * _e685) * exp((((0.5f - _e690) * (_e690 - 0.5f)) * 60f)))) + ((0.35f * _e709) * step(0.8f, fract((_e488 * 0.29f)))))));
}
fn drOpen_f(rd_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
var param_57: vec2<f32>;
var param_58: f32;
var param_59: f32;
let _e469 = given.uOwn[0i];
let _e474 = (*rd_1)[1u];
let _e475 = (*rd_1);
let _e479 = (_e474 / max(length(_e475.xz), 0.05f));
let _e481 = (*rd_1)[0u];
let _e483 = (*rd_1)[2u];
let _e485 = (_e481 / max(_e483, 0.1f));
let _e488 = given.uTime;
param_54 = vec2<f32>(((_e485 * 1.6f) + (_e488 * 0.006f)), ((_e479 * 9f) + 2f));
let _e494 = noise_f((&param_54));
param_55 = vec2<f32>(((_e485 * 5f) + (_e488 * 0.01f)), (_e479 * 26f));
let _e501 = noise_f((&param_55));
let _e503 = ((_e494 * 0.65f) + (0.35f * _e501));
let _e506 = given.uKind[0i];
let _e508 = mix(vec3<f32>(0.3f, 0.45f, 0.65f), (_e506 * _e506), vec3<f32>(0.6f, 0.6f, 0.6f));
let _e511 = given.uKind[1i];
let _e517 = mix(mix(vec3<f32>(1.1f, 0.95f, 0.75f), ((_e511 * _e511) * 1.3f), vec3<f32>(0.65f, 0.65f, 0.65f)), vec3<f32>(1.5f, 0.62f, 0.28f), vec3((0.5f * clamp(_e469, 0f, 1f))));
let _e525 = given.uPad;
let _e530 = (1f - (0.9f * clamp(-(_e469), 0f, 1f)));
let _e539 = mix(((mix(_e517, _e508, vec3(smoothstep(0f, 0.5f, (_e479 + (0.06f * (_e503 - 0.5f)))))) * (0.9f + (0.35f * _e525))) * _e530), ((_e517 * _e530) * 1.15f), vec3(((0.5f * smoothstep(0.5f, 0.8f, _e503)) * smoothstep(0f, 0.06f, _e479))));
param_56 = vec2<f32>(((_e485 * 2.1f) + 4f), 1f);
let _e543 = noise_f((&param_56));
param_57 = vec2<f32>((_e485 * 13f), 7f);
let _e547 = noise_f((&param_57));
let _e552 = drSky;
param_58 = (_e479 - (((0.05f * _e543) + (0.012f * _e547)) - 0.005f));
param_59 = 0.003f;
let _e557 = drIn_f((&param_58), (&param_59));
return mix(_e539, mix((_e539 * 0.55f), (mix(_e552, _e508, vec3<f32>(0.4f, 0.4f, 0.4f)) * 0.5f), vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(_e557));
}
fn drTree_f(p_4: ptr<function, vec2<f32>>, seed: ptr<function, f32>) -> f32 {
var param_60: f32;
var param_61: f32;
var phi_6332_: f32;
var phi_6331_: f32;
var phi_6330_: i32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
let _e465 = (*p_4)[1u];
let _e467 = (*seed);
let _e472 = given.uTime;
let _e474 = (*seed);
let _e478 = (*p_4)[1u];
let _e482 = (*p_4)[0u];
(*p_4)[0u] = (_e482 + ((0.012f * sin(((_e465 * 9f) + _e467))) + ((0.004f * sin(((_e472 * 0.4f) + _e474))) * _e478)));
phi_6332_ = 1f;
phi_6331_ = 10f;
phi_6330_ = 0i;
loop {
let _e485 = phi_6332_;
let _e487 = phi_6331_;
let _e489 = phi_6330_;
local_2 = _e487;
if (_e489 < 9i) {
let _e491 = f32(_e489);
let _e492 = (*p_4)[1u];
let _e493 = clamp(_e492, 0f, 0.17f);
let _e494 = (*p_4)[0u];
let _e495 = (*p_4)[1u];
let _e504 = (*seed);
let _e511 = (*p_4)[1u];
(*p_4)[1u] = (_e511 - (0.13f + (0.04f * sin(((_e504 * 5f) + (_e491 * 1.9f))))));
let _e513 = (*seed);
param_60 = (0.17f * sin((_e513 + (_e491 * 2.3f))));
let _e518 = rot_f((&param_60));
let _e519 = (*p_4);
(*p_4) = (_e518 * _e519);
let _e521 = (*p_4)[0u];
(*p_4)[0u] = abs(_e521);
let _e523 = (*seed);
param_61 = (-0.36f + (0.09f * sin(((_e523 * 3f) + (_e491 * 1.3f)))));
let _e530 = rot_f((&param_61));
let _e531 = (*p_4);
(*p_4) = ((_e530 * _e531) * 1.28f);
local_3 = (_e485 * 1.28f);
local_4 = min(_e487, (((length(vec2<f32>(_e494, (_e495 - _e493))) - 0.013f) + (0.02f * _e493)) / _e485));
continue;
} else {
break;
}
continuing {
let _e540 = local_3;
phi_6332_ = _e540;
let _e543 = local_4;
phi_6331_ = _e543;
phi_6330_ = (_e489 + 1i);
}
}
let _e537 = local_2;
return _e537;
}
fn drBehind_f(p_5: ptr<function, vec2<f32>>, ro_1: ptr<function, vec3<f32>>, rd_2: ptr<function, vec3<f32>>, night: ptr<function, f32>, gold: ptr<function, f32>) -> vec3<f32> {
var param_62: vec3<f32>;
var m_1: vec4<f32>;
var param_63: vec2<f32>;
var param_64: vec2<f32>;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: f32;
var param_68: vec3<f32>;
var param_69: vec3<f32>;
var param_70: vec3<f32>;
var param_71: f32;
var param_72: f32;
var param_73: vec2<f32>;
var param_74: f32;
var param_75: f32;
var param_76: f32;
var tp: vec2<f32>;
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: f32;
var param_80: vec2<f32>;
var param_81: f32;
var param_82: vec2<f32>;
var param_83: f32;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: vec2<f32>;
var param_88: vec2<f32>;
var param_89: vec2<f32>;
var param_90: f32;
var param_91: f32;
var param_92: f32;
var param_93: f32;
var param_94: vec2<f32>;
var param_95: vec2<f32>;
var param_96: f32;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var phi_6333_: vec3<f32>;
var phi_6335_: f32;
var phi_6340_: vec3<f32>;
var phi_6341_: vec3<f32>;
var phi_6338_: i32;
var local_5: vec3<f32>;
var phi_6342_: vec3<f32>;
var local_6: vec3<f32>;
let _e506 = (*rd_2)[1u];
let _e507 = (_e506 * 1.4f);
let _e510 = given.uOwn[2i];
let _e512 = clamp(-(_e510), 0f, 1f);
let _e513 = clamp(_e510, 0f, 1f);
let _e514 = (*night);
let _e517 = (*gold);
let _e519 = mix(mix(vec3<f32>(0.3f, 0.5f, 0.8f), vec3<f32>(0.03f, 0.05f, 0.12f), vec3(_e514)), vec3<f32>(0.5f, 0.48f, 0.6f), vec3(_e517));
let _e520 = (*night);
let _e523 = (*gold);
let _e525 = mix(mix(vec3<f32>(1.7f, 1.4f, 1.05f), vec3<f32>(0.14f, 0.2f, 0.34f), vec3(_e520)), vec3<f32>(1.9f, 0.75f, 0.3f), vec3(_e523));
let _e528 = given.uKind[0i];
param_62 = _e525;
let _e529 = drGrey_f((&param_62));
let _e533 = given.uDrone;
let _e536 = mix(_e525, ((_e528 * _e529) * 1.5f), vec3((0.2f * _e533)));
let _e538 = (*p_5)[0u];
let _e542 = (*p_5)[1u];
param_63 = vec2<f32>((0.5f + (0.55f * _e538)), clamp((0.75f - (1.1f * _e542)), 0f, 1f));
let _e547 = piece_f((&param_63));
m_1 = _e547;
let _e548 = (*p_5)[0u];
let _e551 = given.uTime;
let _e554 = (*p_5)[1u];
param_64 = vec2<f32>(((_e548 * 1.8f) + (_e551 * 0.008f)), ((_e554 * 6f) + 2f));
let _e558 = noise_f((&param_64));
let _e559 = (*p_5)[0u];
let _e563 = (*p_5)[1u];
param_65 = vec2<f32>(((_e559 * 5f) + (_e551 * 0.013f)), ((_e563 * 19f) + 7f));
let _e567 = noise_f((&param_65));
let _e568 = (*p_5)[0u];
let _e577 = given.uPad;
let _e585 = (*p_5)[0u];
let _e587 = (*rd_2)[1u];
let _e591 = length(vec2<f32>((_e585 - 0.36f), ((_e587 * 2.45f) - 0.44f)));
let _e592 = (*night);
param_66 = (_e591 - 0.032f);
param_67 = 0.003f;
let _e595 = drIn_f((&param_66), (&param_67));
let _e603 = _e547.xyz;
param_68 = _e603;
let _e604 = drGrey_f((&param_68));
param_69 = _e536;
let _e608 = drGrey_f((&param_69));
let _e612 = m_1[3u];
let _e624 = mix((mix((mix(_e536, _e519, vec3(smoothstep(0f, 0.34f, ((_e507 - (0.06f * _e568)) - (0.04f * _e558))))) * (1f + (0.3f * _e577))), (_e536 * vec3<f32>(0.5f, 0.58f, 0.7f)), vec3((0.75f * _e512))) + ((vec3<f32>(0.5f, 0.55f, 0.6f) * _e592) * (_e595 + (0.25f * exp((-6f * _e591)))))), mix((_e536 * 1.1f), (((_e603 / vec3(max(_e604, 0.1f))) * _e608) * 0.85f), vec3((0.62f * clamp((_e612 * 1.4f), 0f, 1f)))), vec3((0.65f * smoothstep(0.5f, 0.85f, ((_e558 * 0.7f) + (_e567 * 0.35f))))));
let _e627 = given.uOwn[5i];
let _e628 = max(_e627, 0f);
let _e630 = max(-(_e627), 0f);
phi_6333_ = _e624;
if ((_e628 + _e630) > 0f) {
let _e635 = given.uKind[1i];
let _e646 = (*night);
let _e653 = (*night);
phi_6333_ = mix(_e624, (((mix(((_e635 * _e635) * 1.5f), ((_e528 * _e528) * 0.75f), vec3(smoothstep(0f, 0.36f, (_e507 + (0.08f * (_e558 - 0.5f)))))) * (1f - (0.85f * _e646))) * (0.85f + (0.35f * _e577))) + (_e519 * _e653)), vec3((0.6f * abs(_e627))));
}
let _e661 = phi_6333_;
let _e662 = drSky;
let _e664 = drKey;
let _e667 = mix(_e661, ((_e662 * 0.2f) + (vec3<f32>(0.03f, 0.025f, 0.025f) * _e664)), vec3<f32>(0.6f, 0.6f, 0.6f));
let _e668 = vec3(_e512);
let _e671 = mix(mix(vec3<f32>(0.24f, 0.3f, 0.1f), vec3<f32>(0.85f, 0.87f, 0.92f), _e668), vec3<f32>(0.5f, 0.3f, 0.08f), vec3(_e513));
let _e674 = given.uRes[1u];
let _e675 = (1.5f / _e674);
let _e678 = given.uKind[3i];
param_70 = _e678;
let _e679 = drGrey_f((&param_70));
let _e684 = given.uPhrase;
let _e688 = mix(vec3<f32>(1f, 1f, 1f), (_e678 / vec3(max(_e679, 0.1f))), vec3((0.6f * min(_e684, 1f))));
let _e692 = (*p_5)[0u];
let _e698 = (*p_5)[0u];
param_71 = (((_e507 - 0.07f) - (0.025f * sin(((_e692 * 2.3f) + 1f)))) - (0.008f * sin((_e698 * 11f))));
param_72 = (4.5f / _e674);
let _e704 = drIn_f((&param_71), (&param_72));
let _e707 = (*p_5)[0u];
let _e708 = step(_e707, 0.09f);
let _e709 = mix(0.56f, 0.92f, _e708);
let _e710 = (*p_5)[0u];
let _e711 = mix(0.56f, -0.4f, _e708);
let _e713 = (*rd_2)[1u];
let _e716 = vec2(_e709);
param_73 = (vec2<f32>((_e710 - _e711), (_e713 * 2.5f)) / _e716);
param_74 = mix(4.1f, 1.3f, _e708);
let _e719 = drTree_f((&param_73), (&param_74));
param_75 = (_e719 * _e709);
param_76 = (2.4f / _e674);
let _e725 = drIn_f((&param_75), (&param_76));
let _e729 = (*p_5)[0u];
let _e731 = (*rd_2)[1u];
let _e736 = (((vec2<f32>((_e729 - _e711), (_e731 * 2.5f)) / _e716) - vec2<f32>(0f, 0.4f)) * vec2<f32>(0.85f, 1.15f));
tp = _e736;
let _e737 = (*p_5);
param_77 = (_e737 * 130f);
let _e739 = noise_f((&param_77));
let _e740 = (*p_5);
param_78 = ((_e740 * 26f) + vec2<f32>(4f, 4f));
let _e743 = noise_f((&param_78));
phi_6335_ = _e739;
if (_e510 > 0f) {
param_79 = 0.6f;
let _e746 = rot_f((&param_79));
let _e747 = (*p_5);
param_80 = ((_e746 * _e747) * 210f);
let _e750 = noise_f((&param_80));
param_81 = 1.1f;
let _e753 = rot_f((&param_81));
let _e754 = (*p_5);
param_82 = ((_e753 * _e754) * 400f);
let _e757 = noise_f((&param_82));
phi_6335_ = ((((0.4f * _e739) + (0.36f * _e750)) + (0.34f * _e757)) - 0.05f);
}
let _e762 = phi_6335_;
let _e769 = (_e513 * (1f - smoothstep(0.14f, 0.31f, (length(_e736) + (0.2f * (_e743 - 0.5f))))));
let _e774 = tp[1u];
let _e777 = tp[0u];
let _e782 = drSky;
let _e783 = drKey;
let _e797 = (*ro_1)[1u];
let _e800 = (*rd_2)[1u];
let _e802 = ((-1.7f - _e797) / min(_e800, -0.004f));
let _e804 = (*rd_2)[2u];
let _e805 = (_e802 * _e804);
let _e807 = (*ro_1)[0u];
let _e809 = (*rd_2)[0u];
let _e811 = (_e807 + (_e802 * _e809));
let _e813 = clamp((_e805 * 0.00625f), 0f, 1f);
let _e824 = drSky;
let _e825 = drKey;
let _e833 = drSky;
let _e834 = drKey;
let _e849 = drPx;
param_83 = (abs(((_e811 - 0.9f) - (((0.004f * _e805) * _e805) * exp((_e805 * -0.03f))))) - 1f);
param_84 = (0.1f + ((2f * _e802) * _e849));
let _e852 = drIn_f((&param_83), (&param_84));
let _e859 = (*rd_2)[1u];
param_85 = (_e859 + 0.006f);
param_86 = _e675;
let _e861 = drIn_f((&param_85), (&param_86));
let _e863 = mix(mix(mix(mix(_e661, (mix(_e661, _e667, vec3<f32>(0.55f, 0.55f, 0.55f)) * _e688), vec3(_e704)), (_e667 * mix(0.8f, 0.45f, _e708)), vec3((mix(0.85f, 0.95f, _e708) * _e725))), (mix(vec3<f32>(0.55f, 0.12f, 0.03f), vec3<f32>(0.8f, 0.42f, 0.05f), vec3(clamp(((((_e743 * 0.7f) + (_e762 * 0.5f)) + _e774) - _e777), 0f, 1f))) * (_e782 + (_e783 * 0.28f))), vec3(((0.9f * smoothstep(0.42f, 0.6f, ((_e762 + (_e769 * 0.75f)) - 0.35f))) * smoothstep(0f, 0.15f, _e769)))), mix(mix(((_e671 * mix(vec3<f32>(0.72f, 0.72f, 0.72f), (_e688 * 1.15f), vec3(smoothstep(-0.5f, 0.5f, (2f * sin(((_e811 * 0.75f) + (0.06f * _e805)))))))) * (_e824 + (_e825 * 0.4f))), ((mix(vec3<f32>(0.5f, 0.42f, 0.3f), vec3<f32>(0.7f, 0.71f, 0.75f), _e668) * (0.85f + (0.3f * _e567))) * (_e833 + (_e834 * 0.5f))), vec3(_e852)), _e667, vec3((sqrt(_e813) * 0.75f))), vec3(_e861));
phi_6340_ = _e863;
if (_e627 > 0f) {
let _e865 = (*p_5)[0u];
let _e866 = (_e865 * _e802);
param_87 = vec2<f32>((_e866 * 0.8f), ((_e805 * 0.5f) + (_e551 * 0.12f)));
let _e873 = noise_f((&param_87));
param_88 = vec2<f32>(((_e866 * 2.8f) + (_e551 * 0.1f)), (_e805 * 1.6f));
let _e880 = noise_f((&param_88));
let _e887 = given.uKind[1i];
let _e893 = drSky;
let _e895 = drKey;
let _e899 = drKey;
let _e903 = (*p_5)[0u];
let _e905 = abs((_e903 + 0.15f));
let _e912 = (*p_5)[0u];
let _e916 = (*p_5)[0u];
param_89 = vec2<f32>((_e916 * 22f), 3f);
let _e919 = noise_f((&param_89));
let _e921 = (*p_5)[0u];
param_90 = ((_e507 - (0.11f * smoothstep(0.18f, 0.75f, _e912))) - ((0.012f * _e919) * step(0.16f, _e921)));
param_91 = (3f / _e674);
let _e926 = drIn_f((&param_90), (&param_91));
let _e929 = (*rd_2)[1u];
param_92 = _e929;
param_93 = _e675;
let _e930 = drIn_f((&param_92), (&param_93));
phi_6340_ = mix(_e863, mix(mix(_e661, mix(_e667, _e661, vec3<f32>(0.5f, 0.5f, 0.5f)), vec3(_e926)), ((mix(((_e528 * _e528) * 0.28f), (_e887 * _e887), vec3((0.04f + (0.3f * _e813)))) * ((_e893 * 1.1f) + (_e895 * 0.28f))) + (((_e899 * 0.16f) * smoothstep(0.6f, 0.95f, ((_e873 * 0.6f) + (0.4f * _e880)))) * exp((_e905 * -2.2f)))), vec3(_e930)), vec3(_e628));
}
let _e936 = phi_6340_;
phi_6342_ = _e936;
if (_e627 < 0f) {
let _e940 = given.uKind[2i];
let _e944 = drSky;
let _e946 = drKey;
phi_6341_ = _e661;
phi_6338_ = 0i;
loop {
let _e951 = phi_6341_;
let _e953 = phi_6338_;
local_5 = _e951;
if (_e953 < 5i) {
let _e955 = f32(_e953);
let _e956 = (*p_5)[0u];
let _e961 = ((_e956 * (1.1f + (0.35f * _e955))) + (_e955 * 7.3f));
param_94 = vec2<f32>((_e961 * 1.7f), _e955);
let _e968 = noise_f((&param_94));
param_95 = vec2<f32>((_e961 * 11f), 9f);
let _e974 = noise_f((&param_95));
let _e982 = (_e507 - (((0.26f - (0.082f * _e955)) + ((0.15f - (0.016f * _e955)) * (_e968 - 0.35f))) + (0.02f * (_e974 - 0.5f))));
param_96 = _e982;
param_97 = (3f / _e674);
let _e992 = drIn_f((&param_96), (&param_97));
local_6 = mix(_e951, mix(mix((mix((_e940 * _e940), (_e528 * _e528), vec3<f32>(0.35f, 0.35f, 0.35f)) * ((_e944 * 0.9f) + (_e946 * 0.18f))), _e661, vec3((0.82f - (0.2f * _e955)))), _e661, vec3(((0.5f * (1f - smoothstep(-0.12f, 0f, _e982))) * (1f - (0.15f * _e955))))), vec3(_e992));
continue;
} else {
break;
}
continuing {
let _e1036 = local_6;
phi_6341_ = _e1036;
phi_6338_ = (_e953 + 1i);
}
}
let _e998 = local_5;
phi_6342_ = mix(_e936, _e998, vec3(_e630));
}
let _e1001 = phi_6342_;
let _e1002 = (*rd_2)[1u];
let _e1004 = (*p_5)[0u];
let _e1015 = drSky;
let _e1016 = drKey;
param_98 = (((_e1002 - 0.011f) - (0.002f * sin((_e1004 * 31f)))) - (0.004f * _e567));
param_99 = (3f / _e674);
let _e1024 = drIn_f((&param_98), (&param_99));
let _e1026 = (*rd_2)[1u];
return mix(_e1001, mix(((mix(_e671, vec3<f32>(0.1f, 0.13f, 0.12f), vec3((0.7f * _e512))) * 0.45f) * (_e1015 + (_e1016 * 0.25f))), _e667, vec3<f32>(0.16f, 0.16f, 0.16f)), vec3((((1f - abs(_e627)) * _e1024) * smoothstep(-0.03f, -0.026f, _e1026))));
}
fn drAlong_f(q_3: ptr<function, vec2<f32>>, beside: ptr<function, f32>) -> f32 {
var param_100: f32;
var v_2: vec2<f32>;
var v_3: vec2<f32>;
var phi_6287_: f32;
var phi_1293_: bool;
var phi_1309_: bool;
var phi_6283_: f32;
var phi_6284_: f32;
var phi_6282_: f32;
let _e465 = drG;
if _e465 {
(*beside) = 0f;
let _e467 = (*q_3)[0u];
return _e467;
}
let _e468 = (*q_3);
(*q_3) = (_e468 * vec2<f32>(0.5714286f, 0.5714286f));
let _e472 = given.uOwn[6i];
if (_e472 > 0f) {
param_100 = (1.5707964f * _e472);
let _e475 = rot_f((&param_100));
let _e476 = (*q_3);
(*q_3) = (_e475 * _e476);
let _e478 = max(_e472, 0f);
let _e479 = (2.3f * _e478);
let _e481 = (*q_3)[1u];
phi_6287_ = 1f;
if (_e481 < 0f) {
let _e483 = (*q_3);
(*q_3) = -(_e483);
phi_6287_ = -1f;
}
let _e486 = phi_6287_;
let _e488 = (*q_3)[0u];
let _e490 = floor((_e488 + 0.5f));
let _e491 = (*q_3)[0u];
let _e494 = abs(_e490);
let _e500 = select(1f, -1f, ((_e494 - (floor((_e494 / 2f)) * 2f)) > 0.5f));
let _e501 = (*q_3)[1u];
let _e504 = ((_e501 < _e479) && (_e494 < 4.5f));
phi_1293_ = _e504;
if !(_e504) {
phi_1293_ = ((abs((_e491 - _e490)) < 0.5f) && (_e490 == -4f));
}
let _e510 = phi_1293_;
if _e510 {
let _e511 = min(_e494, 4f);
let _e512 = (_e511 < 0.5f);
phi_1309_ = _e512;
if !(_e512) {
phi_1309_ = ((_e490 < 0f) == (_e500 > 0f));
}
let _e518 = phi_1309_;
let _e519 = select(-1f, 1f, _e518);
let _e520 = (*q_3)[0u];
(*beside) = (abs((_e520 - clamp(_e490, -4f, 4f))) * 1.75f);
let _e526 = (1.5707964f * _e511);
let _e528 = (_e478 * 4.6f);
let _e533 = (*q_3)[1u];
return (((_e486 * _e519) * ((_e511 * (_e526 + _e528)) + ((_e519 * _e500) * _e533))) * 1.75f);
}
let _e538 = (*q_3)[0u];
let _e540 = (*q_3)[1u];
let _e544 = vec2<f32>((_e538 - 0.5f), (max((_e540 - _e479), 0f) - 0.00001f));
v_2 = _e544;
let _e545 = length(_e544);
let _e547 = min(floor(_e545), 3f);
(*beside) = (abs(((_e545 - _e547) - 0.5f)) * 1.75f);
let _e567 = v_2[1u];
let _e569 = v_2[0u];
return (((_e486 * select(1f, -1f, ((_e547 - (floor((_e547 / 2f)) * 2f)) > 0.5f))) * ((((1.5707964f * _e547) * _e547) + (_e479 * ((2f * _e547) + 1f))) + ((_e547 + 0.5f) * atan2(_e567, -(_e569))))) * 1.75f);
}
let _e577 = (*q_3)[1u];
let _e579 = select(1f, -1f, (_e577 < 0f));
let _e580 = (*q_3);
(*q_3) = (_e580 * _e579);
let _e582 = (*q_3);
let _e583 = (_e582 - vec2<f32>(0.5f, -0.00001f));
v_3 = _e583;
let _e584 = length(_e583);
let _e586 = min(floor(_e584), 3f);
let _e588 = (*q_3)[0u];
let _e590 = abs((_e588 + 4f));
let _e595 = v_3[1u];
let _e597 = v_3[0u];
(*beside) = abs(((_e584 - _e586) - 0.5f));
phi_6283_ = _e579;
if ((_e586 - (floor((_e586 / 2f)) * 2f)) > 0.5f) {
phi_6283_ = -(_e579);
}
let _e612 = phi_6283_;
let _e613 = (*beside);
phi_6284_ = (((1.5707964f * _e586) * _e586) + ((_e586 + 0.5f) * atan2(_e595, -(_e597))));
phi_6282_ = _e612;
if (_e590 < _e613) {
(*beside) = _e590;
let _e615 = (*q_3)[1u];
phi_6284_ = (25.132742f + _e615);
phi_6282_ = _e579;
}
let _e618 = phi_6284_;
let _e620 = phi_6282_;
let _e621 = (*beside);
(*beside) = (_e621 * 1.75f);
return ((_e620 * _e618) * 1.75f);
}
fn drMeet_f(ro_2: ptr<function, vec3<f32>>, rd_3: ptr<function, vec3<f32>>, i_6: ptr<function, f32>, px_2: ptr<function, f32>, foc_1: ptr<function, f32>) {
var param_101: f32;
var hs: vec3<f32>;
var param_102: f32;
var param_103: vec3<f32>;
var param_104: vec3<f32>;
var param_105: vec3<f32>;
var param_106: vec3<f32>;
var param_107: vec3<f32>;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var phi_1157_: bool;
let _e476 = (*i_6);
let _e478 = drOne[2u];
let _e479 = (_e476 == _e478);
phi_1157_ = _e479;
if !(_e479) {
let _e481 = (*i_6);
let _e483 = drTwo[2u];
phi_1157_ = (_e481 == _e483);
}
let _e486 = phi_1157_;
if _e486 {
return;
}
let _e487 = (*i_6);
param_101 = _e487;
drStand_f((&param_101));
let _e488 = (*i_6);
param_102 = _e488;
let _e489 = drSize_f((&param_102));
hs = _e489;
let _e490 = (*ro_2);
let _e491 = drP;
param_103 = (_e490 - _e491);
let _e493 = drInto_f((&param_103));
let _e495 = hs[1u];
let _e497 = hs[2u];
let _e501 = (*rd_3);
param_104 = _e501;
let _e502 = drInto_f((&param_104));
param_105 = (_e493 - vec3<f32>(0f, _e495, -(_e497)));
param_106 = _e502;
param_107 = _e489;
let _e503 = (*px_2);
param_108 = _e503;
let _e504 = (*foc_1);
param_109 = _e504;
let _e505 = drBox_f((&param_105), (&param_106), (&param_107), (&param_108), (&param_109), (&param_110));
let _e506 = param_110;
if (_e505 < 0.02f) {
return;
}
let _e509 = drOne[0u];
if (_e506 < _e509) {
let _e511 = drOne;
drTwo = _e511;
let _e512 = (*i_6);
drOne = vec4<f32>(_e506, _e505, _e512, 0f);
} else {
let _e515 = drTwo[0u];
if (_e506 < _e515) {
let _e517 = (*i_6);
drTwo = vec4<f32>(_e506, _e505, _e517, 0f);
}
}
return;
}
fn drWalk_f(ro_3: ptr<function, vec3<f32>>, rd_4: ptr<function, vec3<f32>>, t0_: ptr<function, f32>, t1_: ptr<function, f32>, px_3: ptr<function, f32>, foc_2: ptr<function, f32>) {
var param_111: vec2<f32>;
var param_112: f32;
var param_113: f32;
var param_114: vec3<f32>;
var param_115: vec3<f32>;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var phi_6293_: i32;
var phi_6294_: f32;
var phi_6295_: i32;
var phi_1553_: bool;
var phi_6296_: f32;
var phi_6297_: i32;
var phi_1667_: bool;
drTwo = vec4<f32>(10000f, 0f, -10000f, 0f);
drOne = vec4<f32>(10000f, 0f, -10000f, 0f);
drTwo[2u] = -20000f;
let _e475 = (*t1_);
let _e476 = (*t0_);
let _e478 = (*rd_4);
let _e481 = ((_e475 - _e476) * length(_e478.xz));
let _e482 = drG;
if _e482 {
phi_6293_ = 1i;
} else {
let _e487 = given.uOwn[3i];
phi_6293_ = i32(clamp(ceil((_e481 * 1.4285715f)), 1f, (8f + floor((14f * max(-(_e487), 0f))))));
}
let _e496 = phi_6293_;
let _e497 = (*t1_);
let _e498 = (*t0_);
let _e500 = f32(_e496);
let _e501 = ((_e497 - _e498) / _e500);
let _e502 = drG;
if _e502 {
phi_6294_ = 0.5f;
} else {
phi_6294_ = ((0.5f * _e481) / _e500);
}
let _e506 = phi_6294_;
phi_6295_ = 0i;
loop {
let _e508 = phi_6295_;
if (_e508 < _e496) {
let _e510 = (*t0_);
let _e514 = (_e510 + ((f32(_e508) + 0.5f) * _e501));
let _e516 = drOne[1u];
let _e517 = (_e516 > 0.97f);
phi_1553_ = _e517;
if _e517 {
let _e521 = drOne[0u];
phi_1553_ = ((_e514 - (0.5f * _e501)) > (_e521 + 1f));
}
let _e525 = phi_1553_;
if _e525 {
break;
}
let _e526 = (*ro_3);
let _e527 = (*rd_4);
param_111 = (_e526 + (_e527 * _e514)).xz;
let _e531 = drAlong_f((&param_111), (&param_112));
let _e532 = param_112;
let _e533 = drGap_f();
param_113 = ((_e531 / _e533) - 2f);
let _e536 = drBack_f((&param_113));
let _e537 = drLie;
let _e538 = drRise;
let _e541 = (_e536 < ((_e537 + _e538) + 4f));
let _e542 = drW;
let _e546 = given.uOwn[7i];
if (_e532 > ((((0.5f * _e542) * (1f + (0.25f * abs(_e546)))) + min(_e506, 0.36f)) + select(0.05f, 0.3f, _e541))) {
continue;
}
if _e541 {
let _e556 = drH;
phi_6296_ = ((_e556 * select(1f, 1.25f, (_e546 < 0f))) + 0.1f);
} else {
phi_6296_ = 0.12f;
}
let _e562 = phi_6296_;
let _e565 = drGap_f();
let _e568 = drT;
let _e572 = drGap_f();
let _e575 = drFirst;
let _e577 = drFirst;
let _e578 = drN;
phi_6297_ = 0i;
loop {
let _e583 = phi_6297_;
let _e584 = (_e546 < 0f);
phi_1667_ = _e584;
if !(_e584) {
let _e588 = given.uOwn[1i];
phi_1667_ = (_e588 > 0.5f);
}
let _e591 = phi_1667_;
if (_e583 < select(6i, 9i, _e591)) {
let _e595 = (max(ceil((((_e531 - _e562) - _e506) / _e565)), _e575) + f32(_e583));
if (_e595 > min(floor(((((_e531 + _e568) + 0.05f) + _e506) / _e572)), ((_e577 + _e578) - 1f))) {
break;
}
let _e597 = (*ro_3);
param_114 = _e597;
let _e598 = (*rd_4);
param_115 = _e598;
param_116 = _e595;
let _e599 = (*px_3);
param_117 = _e599;
let _e600 = (*foc_2);
param_118 = _e600;
drMeet_f((&param_114), (&param_115), (&param_116), (&param_117), (&param_118));
continue;
} else {
break;
}
continuing {
phi_6297_ = (_e583 + 1i);
}
}
continue;
} else {
break;
}
continuing {
phi_6295_ = (_e508 + 1i);
}
}
return;
}
fn drTop_f(x: ptr<function, f32>) -> f32 {
var param_119: f32;
var phi_6325_: f32;
let _e462 = (*x);
let _e464 = (*x);
if ((_e462 > 6.35f) && (_e464 < 7.5f)) {
phi_6325_ = 1.5f;
} else {
let _e467 = (*x);
param_119 = ceil(((_e467 - 0.2f) * 2.173913f));
let _e471 = drBase_f((&param_119));
phi_6325_ = _e471;
}
let _e473 = phi_6325_;
return _e473;
}
fn render_f(p_6: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro_4: vec3<f32>;
var rd_5: vec3<f32>;
var wall: vec3<f32>;
var param_120: f32;
var param_121: f32;
var foot: vec3<f32>;
var param_122: vec3<f32>;
var param_123: vec3<f32>;
var param_124: f32;
var param_125: f32;
var param_126: f32;
var param_127: f32;
var one: vec4<f32>;
var two: vec4<f32>;
var param_128: vec2<f32>;
var param_129: f32;
var param_130: vec3<f32>;
var param_131: f32;
var param_132: vec3<f32>;
var param_133: vec3<f32>;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var q_4: vec2<f32>;
var param_138: f32;
var param_139: f32;
var param_140: vec2<f32>;
var nz_1: vec3<f32>;
var param_141: vec2<f32>;
var param_142: vec2<f32>;
var param_143: vec2<f32>;
var param_144: vec2<f32>;
var param_145: vec3<f32>;
var param_146: vec3<f32>;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var param_153: vec2<f32>;
var param_154: vec2<f32>;
var param_155: vec3<f32>;
var rr: vec3<f32>;
var param_156: vec2<f32>;
var param_157: vec2<f32>;
var param_158: vec3<f32>;
var param_159: vec3<f32>;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var rw: vec3<f32>;
var param_164: f32;
var param_165: f32;
var param_166: vec3<f32>;
var param_167: f32;
var param_168: vec4<f32>;
var param_169: vec3<f32>;
var param_170: vec3<f32>;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: vec3<f32>;
var param_178: f32;
var param_179: vec3<f32>;
var param_180: f32;
var ball: vec3<f32>;
var param_181: f32;
var param_182: f32;
var param_183: f32;
var n_3: vec3<f32>;
var param_184: f32;
var param_185: f32;
var param_186: vec4<f32>;
var param_187: vec3<f32>;
var param_188: vec3<f32>;
var param_189: f32;
var param_190: f32;
var param_191: f32;
var param_192: f32;
var param_193: f32;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: f32;
var param_199: f32;
var param_200: f32;
var param_201: vec2<f32>;
var param_202: f32;
var param_203: f32;
var param_204: vec3<f32>;
var param_205: vec3<f32>;
var phi_6344_: f32;
var phi_6345_: vec3<f32>;
var phi_6346_: f32;
var phi_6347_: vec3<f32>;
var phi_6348_: f32;
var phi_6349_: f32;
var phi_6350_: f32;
var phi_4444_: bool;
var phi_6351_: bool;
var phi_4450_: bool;
var phi_6352_: f32;
var phi_6353_: f32;
var phi_6354_: f32;
var phi_6355_: f32;
var phi_6356_: f32;
var phi_4596_: bool;
var phi_6392_: f32;
var phi_6357_: vec2<f32>;
var phi_6358_: vec2<f32>;
var phi_6359_: i32;
var phi_6407_: vec2<f32>;
var phi_6408_: vec2<f32>;
var phi_6367_: vec3<f32>;
var phi_6360_: i32;
var phi_6411_: vec3<f32>;
var phi_6366_: vec3<f32>;
var phi_6361_: i32;
var phi_6382_: vec3<f32>;
var phi_6383_: vec3<f32>;
var phi_6384_: vec3<f32>;
var phi_6396_: vec3<f32>;
var phi_6397_: vec3<f32>;
var phi_6412_: vec3<f32>;
var phi_6365_: vec3<f32>;
var phi_6362_: i32;
var phi_6379_: vec3<f32>;
var phi_6413_: vec3<f32>;
var phi_6364_: vec3<f32>;
var phi_6363_: i32;
var local_7: vec3<f32>;
var phi_6368_: i32;
var phi_6372_: vec3<f32>;
var phi_6369_: i32;
var phi_6371_: vec3<f32>;
var phi_6370_: i32;
var phi_6375_: vec3<f32>;
var phi_6374_: i32;
var local_8: vec3<f32>;
var local_9: vec3<f32>;
var local_10: vec3<f32>;
var local_11: vec3<f32>;
var local_12: vec3<f32>;
var local_13: vec3<f32>;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
var local_18: vec3<f32>;
var local_19: vec3<f32>;
var local_20: vec3<f32>;
let _e560 = given.uVar;
drG = (_e560 > 0.5f);
let _e564 = given.uOwn[0i];
let _e567 = given.uOwn[1i];
let _e570 = given.uOwn[2i];
let _e573 = given.uOwn[3i];
let _e576 = given.uOwn[4i];
let _e578 = clamp(-(_e564), 0f, 1f);
let _e579 = clamp(_e564, 0f, 1f);
let _e581 = clamp(-(_e573), 0f, 1f);
let _e582 = clamp(_e573, 0f, 1f);
let _e583 = (_e567 < 0f);
if _e583 {
phi_6344_ = 0.42f;
} else {
let _e584 = drG;
phi_6344_ = select(0.5f, 0.9f, _e584);
}
let _e587 = phi_6344_;
drH = (1f + (_e587 * _e567));
drT = (0.17f - (select(0.06f, 0.12f, _e583) * _e567));
drW = (0.62f - (select(0.3f, 0f, _e583) * _e567));
let _e598 = given.uOwn[6i];
let _e600 = drG;
if ((_e598 < 0f) && !(_e600)) {
let _e604 = max(-(_e598), 0f);
let _e606 = (1f + (0.9f * _e604));
let _e607 = drH;
drH = (_e607 * _e606);
let _e609 = drT;
drT = (_e609 * _e606);
let _e613 = drW;
drW = (_e613 * (1f + (0.6f * _e604)));
}
let _e615 = drT;
let _e616 = drGap_f();
drRest = (1.5707964f - asin((_e615 / _e616)));
let _e620 = drG;
if _e620 {
drN = 23f;
drFirst = -12f;
drLie = 9f;
drRise = 6f;
drNear = 1f;
} else {
drN = 252f;
drFirst = -124f;
drLie = 45f;
drRise = 34f;
drNear = 70f;
}
let _e621 = (_e598 != 0f);
let _e622 = drG;
if (_e621 && !(_e622)) {
let _e625 = max(_e598, 0f);
let _e636 = (1f + (0.9f * max(-(_e598), 0f)));
drN = floor((((252f + (_e625 * 122.5f)) + (_e625 * 92f)) / _e636));
let _e639 = drN;
drFirst = -(floor((_e639 * 0.5f)));
let _e643 = drN;
let _e645 = drLie;
drLie = (_e645 * (_e643 * 0.003968254f));
let _e647 = drN;
let _e649 = drRise;
drRise = (_e649 * (_e647 * 0.003968254f));
drNear = floor((70f / _e636));
}
let _e654 = given.uLoop;
let _e657 = sin((37.699112f * _e654));
drF = ((_e654 + 0.42f) - (_e657 * 0.02122066f));
let _e662 = given.uEnergy;
let _e666 = given.uLow;
let _e669 = given.uMid;
let _e674 = given.uHigh;
drStir = ((0.03f * (0.3f + _e662)) * ((0.3f * (_e666 + _e669)) + (0.6f * _e674)));
let _e679 = given.uCue;
drCue = ((0.28f * _e679) * (1f - _e679));
let _e684 = given.uHits;
drKnock = ((0.6f * _e684) * (1f - _e684));
let _e689 = given.uTravel;
let _e692 = (0.12f * sin((_e689 * 0.02f)));
let _e693 = drG;
if _e693 {
phi_6345_ = vec3<f32>(-0.85f, 0.4f, (-0.22f - _e692));
} else {
phi_6345_ = vec3<f32>(-0.86f, 0.43f, (0.36f + _e692));
}
let _e699 = phi_6345_;
drSun = normalize(_e699);
let _e701 = vec3(_e578);
let _e703 = vec3(_e579);
let _e706 = given.uTone;
drKey = (mix(mix(vec3<f32>(3.3f, 2.5f, 1.55f), vec3<f32>(0.4f, 0.55f, 0.9f), _e701), vec3<f32>(3.6f, 1.6f, 0.5f), _e703) * ((0.85f + (0.35f * _e706)) + (0.15f * _e666)));
let _e715 = given.uPad;
let _e719 = given.uMic;
drSky = (mix(mix(vec3<f32>(0.42f, 0.42f, 0.46f), vec3<f32>(0.08f, 0.11f, 0.2f), _e701), vec3<f32>(0.36f, 0.27f, 0.34f), _e703) * ((1f + (0.2f * _e715)) + (0.15f * _e719)));
let _e723 = drG;
if _e723 {
let _e728 = drKey;
drKey = (_e728 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.8f, 0.95f, 1.2f), vec3(clamp(-(_e570), 0f, 1f))));
}
let _e730 = drKey;
drSide = (_e730 * 0.16f);
let _e732 = drG;
if _e732 {
phi_6346_ = (2.45f + (0.2f * _e582));
} else {
phi_6346_ = 1.3f;
}
let _e736 = phi_6346_;
let _e738 = given.uSpace;
let _e744 = given.uRes[0u];
let _e747 = given.uRes[1u];
let _e751 = ((_e736 * (1.05f - (0.1f * _e738))) * mix(0.6f, 1f, smoothstep(0.5f, 1.3f, (_e744 / _e747))));
let _e752 = drG;
if _e752 {
ro_4 = mix(mix(vec3<f32>(0.1f, 1.05f, -17f), vec3<f32>(1.6f, -1.6f, -14f), vec3(_e581)), vec3<f32>(-4f, 8f, -16f), vec3(_e582));
let _e763 = given.uTime;
let _e768 = ro_4[0u];
ro_4[0u] = (_e768 + (0.25f * sin((_e763 * 0.03f))));
phi_6347_ = vec3<f32>(0.1f, ((1.95f + (0.3f * _e581)) + (0.6f * _e582)), 0f);
} else {
ro_4 = mix(mix(vec3<f32>(5f, 4.6f, -12.5f), vec3<f32>(5.4f, 2.5f, -13f), vec3(_e581)), vec3<f32>(1f, 17f, -5f), vec3(_e582));
let _e775 = given.uTime;
let _e780 = ro_4[0u];
ro_4[0u] = (_e780 + (0.12f * sin((_e775 * 0.04f))));
phi_6347_ = vec3<f32>(0.2f, 0f, 0.6f);
}
let _e783 = phi_6347_;
let _e784 = ro_4;
let _e786 = normalize((_e783 - _e784));
let _e788 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e786));
let _e791 = (*p_6)[0u];
let _e796 = (*p_6)[1u];
let _e799 = normalize((((_e786 * _e751) + (_e788 * _e791)) + (cross(_e786, _e788) * _e796)));
rd_5 = _e799;
drPx = (1f / (_e747 * _e751));
let _e803 = rd_5[1u];
let _e804 = min(_e803, -0.001f);
let _e805 = drG;
if _e805 {
let _e807 = ro_4[2u];
let _e810 = rd_5[2u];
phi_6349_ = ((-0.6f - _e807) / _e810);
} else {
let _e813 = rd_5[2u];
if (_e813 > 0.01f) {
let _e816 = ro_4[2u];
let _e818 = rd_5[2u];
phi_6348_ = ((19f - _e816) / _e818);
} else {
phi_6348_ = 10000f;
}
let _e821 = phi_6348_;
phi_6349_ = _e821;
}
let _e823 = phi_6349_;
let _e824 = drPx;
let _e825 = (_e824 * _e823);
let _e826 = ro_4;
let _e828 = (_e826 + (_e799 * _e823));
wall = _e828;
let _e830 = wall[0u];
let _e831 = (0.3f * _e825);
param_120 = (_e830 - _e831);
let _e833 = drTop_f((&param_120));
let _e834 = wall[0u];
param_121 = (_e834 + _e831);
let _e836 = drTop_f((&param_121));
let _e837 = drG;
if _e837 {
phi_6350_ = min(_e833, _e836);
} else {
phi_6350_ = 0f;
}
let _e840 = phi_6350_;
let _e842 = ro_4[1u];
let _e844 = ((_e840 - _e842) / _e804);
let _e845 = ro_4;
let _e847 = (_e845 + (_e799 * _e844));
foot = _e847;
let _e848 = rd_5[1u];
let _e849 = (_e848 < -0.001f);
phi_4450_ = _e849;
if _e849 {
let _e850 = drG;
if _e850 {
let _e852 = foot[2u];
let _e853 = (_e852 < 0.6f);
phi_4444_ = _e853;
if _e853 {
let _e854 = foot[2u];
phi_4444_ = (_e854 > -0.62f);
}
let _e857 = phi_4444_;
phi_6351_ = _e857;
} else {
phi_6351_ = (_e844 < _e823);
}
let _e860 = phi_6351_;
phi_4450_ = _e860;
}
let _e862 = phi_4450_;
let _e863 = drG;
if _e863 {
let _e865 = ro_4[2u];
let _e868 = rd_5[2u];
phi_6353_ = (-(_e865) / _e868);
} else {
let _e870 = drH;
let _e873 = given.uOwn[7i];
if (_e873 < 0f) {
phi_6352_ = 1.27f;
} else {
phi_6352_ = select(1.02f, 1.2f, (_e873 > 0f));
}
let _e878 = phi_6352_;
let _e880 = ro_4[1u];
phi_6353_ = max((((_e870 * _e878) - _e880) / _e804), 0.3f);
}
let _e885 = phi_6353_;
let _e886 = drG;
if _e886 {
phi_6354_ = _e885;
} else {
phi_6354_ = min(min(_e823, _e844), 60f);
}
let _e890 = phi_6354_;
let _e892 = drG;
let _e894 = ro_4;
param_122 = _e894;
param_123 = _e799;
param_124 = _e885;
param_125 = max(_e885, _e890);
let _e895 = drPx;
param_126 = _e895;
param_127 = select(0.004f, 0f, _e892);
drWalk_f((&param_122), (&param_123), (&param_124), (&param_125), (&param_126), (&param_127));
let _e896 = drOne;
one = _e896;
let _e897 = drTwo;
two = _e897;
let _e899 = one[1u];
let _e900 = (1f - _e899);
let _e902 = two[1u];
let _e903 = (_e900 * _e902);
let _e904 = (_e900 - _e903);
let _e905 = _e847.xz;
param_128 = _e905;
let _e906 = drAlong_f((&param_128), (&param_129));
let _e907 = param_129;
let _e908 = drPx;
let _e910 = rd_5[1u];
let _e913 = ((_e908 * _e844) / max(-(_e910), 0.08f));
let _e914 = (_e904 > 0.01f);
if _e914 {
param_130 = _e847;
param_131 = _e913;
let _e915 = drLit_f((&param_130), (&param_131));
phi_6355_ = _e915;
} else {
phi_6355_ = 0f;
}
let _e917 = phi_6355_;
let _e918 = drH;
let _e921 = given.uOwn[7i];
if (_e921 < 0f) {
phi_6356_ = 1.27f;
} else {
phi_6356_ = select(1.02f, 1.2f, (_e921 > 0f));
}
let _e926 = phi_6356_;
let _e929 = drSun[1u];
let _e930 = ((_e918 * _e926) / _e929);
let _e934 = ((_e862 && (_e904 > 0.02f)) && (_e917 > 0.01f));
phi_4596_ = _e934;
if _e934 {
let _e935 = drW;
phi_4596_ = (_e907 < ((0.5f * _e935) + _e930));
}
let _e940 = phi_4596_;
phi_6392_ = 1f;
if _e940 {
param_132 = (_e847 + vec3<f32>(0f, 0.003f, 0f));
let _e942 = drSun;
param_133 = _e942;
param_134 = 0f;
param_135 = _e930;
param_136 = 0.035f;
param_137 = 0f;
drWalk_f((&param_132), (&param_133), (&param_134), (&param_135), (&param_136), (&param_137));
let _e944 = drOne[1u];
let _e947 = drTwo[1u];
phi_6392_ = ((1f - _e944) * (1f - _e947));
}
let _e951 = phi_6392_;
param_138 = 0.14f;
let _e952 = rot_f((&param_138));
let _e953 = (_e952 * _e905);
q_4 = _e953;
let _e955 = q_4[1u];
let _e957 = floor((_e955 * 1.1111112f));
let _e958 = q_4[1u];
let _e962 = q_4[0u];
param_139 = (_e957 + 40f);
let _e965 = hash11_f((&param_139));
let _e967 = ((_e962 * 0.14285715f) + (_e965 * 5f));
param_140 = (vec2<f32>(_e957, floor(_e967)) + vec2<f32>(60f, 60f));
let _e971 = hash21_f((&param_140));
let _e972 = drG;
if _e972 {
let _e974 = wall[1u];
if (_e974 < _e840) {
phi_6357_ = _e828.xy;
} else {
phi_6357_ = (_e905 * vec2<f32>(1f, 2f));
}
let _e979 = phi_6357_;
phi_6358_ = _e979;
} else {
phi_6358_ = _e953;
}
let _e981 = phi_6358_;
nz_1 = vec3<f32>(0.5f, 0.5f, 0.5f);
let _e982 = drG;
let _e983 = (_e982 || _e914);
phi_6359_ = select(0i, 1i, _e983);
loop {
let _e986 = phi_6359_;
if (_e986 > 0i) {
let _e988 = drG;
if _e988 {
phi_6407_ = (_e981 * 2.1f);
} else {
let _e990 = q_4[0u];
let _e994 = q_4[1u];
phi_6407_ = vec2<f32>(((_e990 * 0.5f) + (_e971 * 30f)), (_e994 * 3f));
}
let _e998 = phi_6407_;
param_141 = _e998;
let _e999 = noise_f((&param_141));
nz_1[0u] = _e999;
let _e1001 = drG;
if _e1001 {
let _e1003 = nz_1[0u];
phi_6408_ = ((_e981 * 6f) + vec2((4f * _e1003)));
} else {
let _e1007 = q_4[0u];
let _e1009 = q_4[1u];
let _e1011 = nz_1[0u];
phi_6408_ = (vec2<f32>((_e1007 * 1.2f), ((_e1009 * 26f) + (9f * _e1011))) + vec2((_e971 * 70f)));
}
let _e1019 = phi_6408_;
param_142 = _e1019;
let _e1020 = noise_f((&param_142));
nz_1[1u] = _e1020;
param_143 = (_e981 * 23f);
let _e1023 = noise_f((&param_143));
nz_1[2u] = _e1023;
continue;
} else {
break;
}
continuing {
phi_6359_ = (_e986 - 1i);
}
}
let _e1026 = drG;
phi_6367_ = vec3<f32>(0f, 0f, 0f);
phi_6360_ = select(0i, 1i, _e1026);
loop {
let _e1029 = phi_6367_;
let _e1031 = phi_6360_;
local_11 = _e1029;
if (_e1031 > 0i) {
let _e1033 = (*p_6);
param_144 = _e1033;
let _e1034 = ro_4;
param_145 = _e1034;
param_146 = _e799;
param_147 = _e578;
param_148 = _e579;
let _e1035 = drBehind_f((&param_144), (&param_145), (&param_146), (&param_147), (&param_148));
let _e1041 = nz_1[1u];
let _e1045 = nz_1[2u];
phi_6411_ = _e1035;
if _e862 {
let _e1053 = drKey;
let _e1055 = drSun[1u];
let _e1058 = drSky;
phi_6411_ = (mix((mix(vec3<f32>(0.46f, 0.42f, 0.34f), vec3<f32>(0.7f, 0.68f, 0.62f), vec3(clamp(-(_e576), 0f, 1f))) * ((0.6f + (0.4f * _e1041)) + (0.4f * _e1045))), vec3<f32>(0.8f, 0.83f, 0.9f), vec3(clamp(-(_e570), 0f, 1f))) * ((((_e1053 * 1.4f) * _e1055) * _e951) + _e1058));
}
let _e1062 = phi_6411_;
local_10 = _e1062;
continue;
} else {
break;
}
continuing {
let _e1608 = local_10;
phi_6367_ = _e1608;
phi_6360_ = (_e1031 - 1i);
}
}
let _e1064 = drG;
let _e1613 = local_11;
phi_6366_ = _e1613;
phi_6361_ = select(0i, 1i, ((!(_e1064) && _e983) && _e862));
loop {
let _e1070 = phi_6366_;
let _e1072 = phi_6361_;
local_13 = _e1070;
if (_e1072 > 0i) {
let _e1075 = abs((((_e958 * 1.1111112f) - _e957) - 0.5f));
param_149 = (0.488f - _e1075);
param_150 = (_e913 * 1.1111112f);
let _e1079 = drIn_f((&param_149), (&param_150));
let _e1086 = drPx;
param_151 = (((0.5f - abs((fract(_e967) - 0.5f))) * 7f) - 0.012f);
param_152 = ((_e1086 * _e844) * 2f);
let _e1089 = drIn_f((&param_151), (&param_152));
let _e1092 = (1f / (1f + (_e913 * 5f)));
let _e1096 = nz_1[1u];
let _e1100 = nz_1[0u];
let _e1105 = nz_1[2u];
let _e1112 = (_e576 < 0f);
if _e1112 {
let _e1115 = nz_1[1u];
phi_6382_ = (vec3<f32>(0.7f, 0.68f, 0.62f) * ((0.9f + (0.2f * _e971)) + ((0.1f * _e1115) * _e1092)));
} else {
let _e1122 = nz_1[1u];
phi_6382_ = (vec3<f32>(0.09f, 0.12f, 0.15f) * ((0.8f + (0.4f * _e971)) + ((0.3f * _e1122) * _e1092)));
}
let _e1128 = phi_6382_;
let _e1129 = abs(_e576);
let _e1130 = vec3(_e1129);
let _e1134 = given.uOwn[5i];
let _e1135 = max(_e1134, 0f);
let _e1146 = (mix((mix(vec3<f32>(0.4f, 0.2f, 0.075f), vec3<f32>(0.62f, 0.36f, 0.15f), vec3(_e971)) * (0.9f + (_e1092 * (((0.34f * (_e1096 - 0.5f)) + (0.3f * (_e1100 - 0.5f))) + (0.12f * (_e1105 - 0.5f)))))), _e1128, _e1130) * (1f - (((0.7f * (1f - _e1135)) * max(_e1079, (_e1089 * 0.8f))) * min(1f, (0.03f / max(_e913, 0.01f))))));
let _e1147 = (_e1134 > 0f);
phi_6384_ = _e1146;
if _e1147 {
param_153 = ((_e905 * 0.16f) + vec2<f32>(3f, 3f));
let _e1150 = noise_f((&param_153));
let _e1152 = foot[0u];
let _e1157 = foot[2u];
let _e1159 = foot[0u];
param_154 = vec2<f32>(((_e1152 * 0.9f) + (3f * _e1150)), ((_e1157 * 3.4f) + _e1159));
let _e1162 = noise_f((&param_154));
let _e1165 = given.uKind[2i];
if (_e1129 < 0.001f) {
phi_6383_ = vec3<f32>(0f, 0f, 0f);
} else {
phi_6383_ = select(vec3<f32>(0.07f, 0.075f, 0.085f), vec3<f32>(0.8f, 0.8f, 0.79f), vec3(_e1112));
}
let _e1172 = phi_6383_;
let _e1179 = nz_1[2u];
phi_6384_ = mix(_e1146, (mix(mix(vec3<f32>(0.6f, 0.46f, 0.3f), (_e1165 * _e1165), vec3<f32>(0.55f, 0.55f, 0.55f)), _e1172, _e1130) * (((0.8f + (0.25f * _e1150)) + ((0.22f * _e1162) * _e1092)) + ((0.2f * _e1179) * _e1092))), vec3(_e1135));
}
let _e1187 = phi_6384_;
let _e1189 = max((_e907 - 0.25f), 0f);
let _e1194 = (1f - (0.45f * exp((_e1189 * -4f))));
let _e1195 = drKey;
let _e1196 = drSun[1u];
let _e1201 = drSky;
let _e1205 = rd_5[1u];
let _e1211 = drSky;
let _e1218 = ((_e1187 * (((((_e1195 * _e1196) * 1.5f) * _e917) * _e951) + (_e1201 * _e1194))) + ((((_e1211 * (0.05f + (0.5f * pow(clamp((1f + _e1205), 0f, 1f), 4f)))) * (0.7f + (0.5f * _e971))) * _e1194) * 0.55f));
phi_6396_ = _e1218;
if _e1147 {
param_155 = _e799;
let _e1219 = drOpen_f((&param_155));
phi_6396_ = mix(_e1218, _e1219, vec3((_e1135 * smoothstep(12f, 75f, _e844))));
}
let _e1225 = phi_6396_;
phi_6412_ = _e1225;
if (_e1134 < 0f) {
let _e1228 = rd_5[0u];
let _e1229 = rd_5[1u];
let _e1232 = rd_5[2u];
let _e1236 = given.uTime;
param_156 = ((_e905 * 1.7f) + vec2<f32>(0f, (_e1236 * 0.2f)));
let _e1240 = noise_f((&param_156));
param_157 = ((_e905 * 4.1f) - vec2((_e1236 * 0.15f)));
let _e1245 = noise_f((&param_157));
let _e1250 = normalize((vec3<f32>(_e1228, -(_e1229), _e1232) + (vec3<f32>(0.012f, 0f, 0.02f) * ((_e1240 + _e1245) - 1f))));
rr = _e1250;
let _e1252 = drH;
let _e1255 = rr[1u];
let _e1259 = drPx;
param_158 = (_e847 + vec3<f32>(0f, 0.004f, 0f));
param_159 = _e1250;
param_160 = 0f;
param_161 = min(((_e1252 * 1.27f) / max(_e1255, 0.02f)), 14f);
param_162 = (_e1259 * 2.5f);
param_163 = 0f;
drWalk_f((&param_158), (&param_159), (&param_160), (&param_161), (&param_162), (&param_163));
let _e1262 = foot[2u];
let _e1265 = rr[2u];
let _e1269 = (_e847 + (_e1250 * ((19f - _e1262) / max(_e1265, 0.05f))));
rw = _e1269;
let _e1272 = given.uKind[0i];
let _e1273 = (_e1272 * _e1272);
let _e1276 = given.uKind[1i];
let _e1279 = rw[1u];
param_164 = (3.2f - _e1279);
param_165 = 0.3f;
let _e1281 = drIn_f((&param_164), (&param_165));
let _e1284 = drSky;
let _e1286 = drKey;
param_166 = _e1269;
param_167 = 0.1f;
let _e1288 = drLit_f((&param_166), (&param_167));
let _e1291 = (mix(_e1273, (_e1276 * _e1276), vec3(_e1281)) * ((_e1284 * 0.9f) + ((_e1286 * 0.5f) * _e1288)));
let _e1293 = drOne[1u];
phi_6397_ = _e1291;
if (_e1293 > 0.02f) {
let _e1295 = drOne;
param_168 = _e1295;
param_169 = _e847;
param_170 = _e1250;
let _e1296 = drSlab_f((&param_168), (&param_169), (&param_170));
let _e1297 = drOne[1u];
phi_6397_ = mix(_e1291, _e1296, vec3(_e1297));
}
let _e1301 = phi_6397_;
let _e1303 = drSky;
let _e1307 = rr[1u];
let _e1315 = drKey;
phi_6412_ = mix(_e1225, (((((_e1273 * 0.16f) * _e1303) + (_e1225 * 0.06f)) + (_e1301 * (0.42f + (0.5f * pow(clamp((1f - _e1307), 0f, 1f), 3f))))) + ((((_e1315 * 0.06f) * _e917) * _e951) * _e1276)), vec3(max(-(_e1134), 0f)));
}
let _e1326 = phi_6412_;
local_12 = _e1326;
continue;
} else {
break;
}
continuing {
let _e1615 = local_12;
phi_6366_ = _e1615;
phi_6361_ = (_e1072 - 1i);
}
}
let _e1328 = drG;
let _e1625 = local_13;
phi_6365_ = _e1625;
phi_6362_ = select(0i, 1i, ((!(_e1328) && _e983) && !(_e862)));
loop {
let _e1335 = phi_6365_;
let _e1337 = phi_6362_;
local_15 = _e1335;
if (_e1337 > 0i) {
let _e1340 = wall[1u];
param_171 = (3.2f - _e1340);
param_172 = _e825;
let _e1342 = drIn_f((&param_171), (&param_172));
let _e1344 = mix(vec3<f32>(0.3f, 0.4f, 0.36f), vec3<f32>(0.75f, 0.72f, 0.62f), vec3(_e1342));
let _e1351 = mix(_e1344, (_e1344 * select(vec3<f32>(0.3f, 0.45f, 0.4f), vec3<f32>(0.75f, 0.9f, 1.25f), vec3((_e570 < 0f)))), vec3(abs(_e570)));
let _e1354 = given.uOwn[5i];
let _e1359 = max(max(abs(_e1354), abs(_e598)), abs(_e921));
phi_6379_ = _e1351;
if (_e1359 > 0f) {
let _e1363 = given.uKind[0i];
let _e1367 = given.uKind[1i];
let _e1369 = wall[1u];
param_173 = (3.2f - _e1369);
param_174 = _e825;
let _e1371 = drIn_f((&param_173), (&param_174));
phi_6379_ = mix(_e1351, mix((_e1363 * _e1363), (_e1367 * _e1367), vec3(_e1371)), vec3((0.7f * _e1359)));
}
let _e1378 = phi_6379_;
let _e1379 = wall[1u];
param_175 = (_e1379 - 0.75f);
param_176 = _e825;
let _e1381 = drIn_f((&param_175), (&param_176));
let _e1384 = drSky;
let _e1386 = drKey;
param_177 = _e828;
param_178 = 0.05f;
let _e1388 = drLit_f((&param_177), (&param_178));
let _e1391 = (mix(_e1378, vec3<f32>(0.16f, 0.09f, 0.05f), vec3(_e1381)) * ((_e1384 * 0.9f) + ((_e1386 * 0.5f) * _e1388)));
phi_6413_ = _e1391;
if (_e1354 > 0f) {
param_179 = _e799;
let _e1393 = drOpen_f((&param_179));
phi_6413_ = mix(_e1391, _e1393, vec3(max(_e1354, 0f)));
}
let _e1398 = phi_6413_;
local_14 = _e1398;
continue;
} else {
break;
}
continuing {
let _e1627 = local_14;
phi_6365_ = _e1627;
phi_6362_ = (_e1337 - 1i);
}
}
let _e1400 = drG;
let _e1633 = local_15;
phi_6364_ = _e1633;
phi_6363_ = select(0i, 1i, _e1400);
loop {
let _e1403 = phi_6364_;
let _e1405 = phi_6363_;
local_7 = _e1403;
if (_e1405 > 0i) {
let _e1407 = drFirst;
let _e1408 = drN;
param_180 = ((_e1407 + _e1408) - 1f);
let _e1411 = drBack_f((&param_180));
let _e1413 = drLie;
let _e1414 = drLie;
let _e1415 = drRise;
let _e1419 = (smoothstep(0.5f, 4f, _e1411) * (1f - smoothstep(_e1413, (_e1414 + _e1415), _e1411)));
let _e1423 = ro_4;
ball = (vec3<f32>((5.05f + (0.75f * _e1419)), 0.84f, 0f) - _e1423);
if _e621 {
param_181 = 9f;
let _e1425 = drBase_f((&param_181));
let _e1428 = ball[1u];
ball[1u] = (_e1428 + (_e1425 - 0.4f));
}
let _e1430 = ball;
let _e1431 = dot(_e1430, _e799);
let _e1436 = sqrt(max((dot(_e1430, _e1430) - (_e1431 * _e1431)), 0f));
let _e1438 = drPx;
param_182 = (_e1436 - 0.44f);
param_183 = (_e1438 * _e1431);
let _e1440 = drIn_f((&param_182), (&param_183));
let _e1447 = ball;
let _e1449 = normalize(((_e799 * (_e1431 - sqrt(max((0.1936f - (_e1436 * _e1436)), 0f)))) - _e1447));
n_3 = _e1449;
let _e1452 = given.uKind[4i];
let _e1458 = (_e1419 * 1.7f);
param_184 = (abs(dot(_e1449, vec3<f32>(sin(_e1458), cos(_e1458), 0f))) - 0.14f);
param_185 = 0.03f;
let _e1465 = drIn_f((&param_184), (&param_185));
let _e1468 = drKey;
let _e1469 = drSun;
let _e1473 = drSky;
let _e1475 = n_3[1u];
let _e1481 = drKey;
let _e1484 = drSun;
local_16 = mix(_e1403, ((mix(mix(vec3<f32>(0.7f, 0.1f, 0.06f), (_e1452 * 0.8f), vec3((0.3f + (0.3f * _e684)))), vec3<f32>(0.85f, 0.8f, 0.7f), vec3(_e1465)) * ((_e1468 * smoothstep(-0.1f, 1f, dot(_e1449, _e1469))) + (_e1473 * (0.6f + (0.4f * _e1475))))) + ((_e1481 * 0.2f) * pow(clamp(dot(reflect(_e799, _e1449), _e1484), 0f, 1f), 30f))), vec3(_e1440));
continue;
} else {
break;
}
continuing {
let _e1635 = local_16;
phi_6364_ = _e1635;
phi_6363_ = (_e1405 - 1i);
}
}
let _e1494 = local_7;
if (_e903 > 0f) {
phi_6368_ = 2i;
} else {
phi_6368_ = select(0i, 1i, (_e899 > 0f));
}
let _e1500 = phi_6368_;
phi_6372_ = (_e1494 * _e904);
phi_6369_ = 0i;
loop {
let _e1502 = phi_6372_;
let _e1504 = phi_6369_;
local_18 = _e1502;
if (_e1504 < _e1500) {
let _e1506 = (_e1504 == 0i);
param_186 = select(_e897, _e896, vec4(_e1506));
let _e1510 = ro_4;
param_187 = _e1510;
param_188 = _e799;
let _e1511 = drSlab_f((&param_186), (&param_187), (&param_188));
local_17 = (_e1502 + (_e1511 * select(_e903, _e899, _e1506)));
continue;
} else {
break;
}
continuing {
let _e1641 = local_17;
phi_6372_ = _e1641;
phi_6369_ = (_e1504 + 1i);
}
}
let _e1515 = drG;
let _e1645 = local_18;
phi_6371_ = _e1645;
phi_6370_ = select(0i, 1i, _e1515);
loop {
let _e1518 = phi_6371_;
let _e1520 = phi_6370_;
local_9 = _e1518;
if (_e1520 > 0i) {
let _e1523 = wall[1u];
param_189 = (_e1523 - _e833);
param_190 = _e825;
let _e1525 = drIn_f((&param_189), (&param_190));
let _e1526 = wall[1u];
param_191 = (_e1526 - _e836);
param_192 = _e825;
let _e1528 = drIn_f((&param_191), (&param_192));
let _e1531 = wall[0u];
param_193 = (abs((_e1531 - 0.9f)) - 1.45f);
param_194 = _e825;
let _e1535 = drIn_f((&param_193), (&param_194));
let _e1536 = wall[1u];
param_195 = (_e1536 - 1.1f);
param_196 = _e825;
let _e1538 = drIn_f((&param_195), (&param_196));
let _e1541 = ((0.5f * (_e1525 + _e1528)) * (1f - (_e1535 * _e1538)));
let _e1542 = wall[0u];
param_197 = (abs((_e1542 - 0.76f)) - 1.78f);
param_198 = _e825;
let _e1546 = drIn_f((&param_197), (&param_198));
let _e1547 = wall[1u];
param_199 = (abs((_e1547 - 1.11f)) - 0.09f);
param_200 = _e825;
let _e1551 = drIn_f((&param_199), (&param_200));
phi_6375_ = _e1518;
phi_6374_ = select(0i, 1i, (_e1541 > 0f));
loop {
let _e1556 = phi_6375_;
let _e1558 = phi_6374_;
local_8 = _e1556;
if (_e1558 > 0i) {
param_201 = _e828.xy;
param_202 = _e840;
param_203 = _e825;
let _e1561 = nz_1;
param_204 = _e1561;
let _e1562 = drStones_f((&param_201), (&param_202), (&param_203), (&param_204));
local_20 = mix(_e1556, _e1562, vec3(_e1541));
continue;
} else {
break;
}
continuing {
let _e1651 = local_20;
phi_6375_ = _e1651;
phi_6374_ = (_e1558 - 1i);
}
}
let _e1567 = nz_1[0u];
let _e1571 = drKey;
let _e1573 = drSky;
let _e1578 = local_8;
local_19 = mix(_e1578, ((vec3<f32>(0.42f, 0.3f, 0.18f) * (0.75f + (0.5f * _e1567))) * ((_e1571 * 0.4f) + _e1573)), vec3((_e1546 * _e1551)));
continue;
} else {
break;
}
continuing {
let _e1647 = local_19;
phi_6371_ = _e1647;
phi_6370_ = (_e1520 - 1i);
}
}
let _e1582 = local_9;
param_205 = _e1582;
let _e1583 = screenOf_f((&param_205));
return _e1583;
}
fn worldStand_f(p_7: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_206: f32;
var phi_6418_: f32;
let _e464 = given.uStand[0u];
param_206 = _e464;
let _e465 = rot_f((&param_206));
let _e466 = (*p_7);
(*p_7) = (_e465 * _e466);
let _e470 = given.uBend[0u];
if (_e470 > 1.5f) {
let _e472 = (6.2831855f / _e470);
let _e473 = (*p_7);
let _e474 = length(_e473);
if (_e474 > 0.00001f) {
let _e477 = (*p_7)[1u];
let _e479 = (*p_7)[0u];
phi_6418_ = atan2(_e477, _e479);
} else {
phi_6418_ = 0f;
}
let _e482 = phi_6418_;
let _e489 = abs(((_e482 - (floor((_e482 / _e472)) * _e472)) - (3.1415927f / _e470)));
(*p_7) = (vec2<f32>(cos(_e489), sin(_e489)) * _e474);
}
let _e496 = given.uBend[1u];
let _e498 = (*p_7);
let _e499 = (*p_7);
let _e504 = (*p_7);
(*p_7) = (_e504 * max(0.2f, (1f + ((0.55f * _e496) * dot(_e498, _e499)))));
let _e508 = given.uBend[2u];
let _e511 = (*p_7)[1u];
let _e514 = given.uTime;
let _e518 = (*p_7)[1u];
let _e526 = (*p_7)[0u];
let _e531 = (*p_7)[0u];
let _e540 = (*p_7);
(*p_7) = (_e540 + (vec2<f32>((sin(((_e511 * 9f) + (_e514 * 0.53f))) + (0.6f * sin(((_e518 * 21f) - (_e514 * 0.71f))))), (sin(((_e526 * 8f) - (_e514 * 0.47f))) + (0.6f * sin(((_e531 * 19f) + (_e514 * 0.67f)))))) * (0.02f * _e508)));
let _e542 = (*p_7);
let _e545 = given.uStand[3u];
let _e549 = given.uStand;
return ((_e542 / vec2(_e545)) + _e549.yz);
}
fn main_1() {
var param_207: vec2<f32>;
var param_208: vec2<f32>;
var param_209: vec3<f32>;
var param_210: vec2<f32>;
var param_211: vec3<f32>;
var param_212: f32;
var param_213: vec3<f32>;
var param_214: vec2<f32>;
var phi_6265_: vec2<f32>;
var phi_6266_: vec3<f32>;
let _e469 = gl_FragCoord_1[0u];
let _e472 = given.uRes[1u];
let _e474 = gl_FragCoord_1[1u];
let _e476 = gl_FragCoord_1;
let _e481 = vec4<f32>(_e469, (_e472 - _e474), _e476.z, _e476.w).xy;
let _e483 = given.uRes;
let _e487 = ((_e481 - (_e483 * 0.5f)) / vec2(_e472));
let _e489 = given.uSize;
let _e492 = (_e487 / vec2((0.5f + _e489)));
let _e494 = given.uWorld;
let _e495 = (_e494 > 0.5f);
phi_6265_ = _e492;
if _e495 {
param_207 = _e492;
let _e496 = worldStand_f((&param_207));
phi_6265_ = _e496;
}
let _e498 = phi_6265_;
param_208 = _e498;
let _e499 = render_f((&param_208));
let _e500 = max(_e499, vec3<f32>(0f, 0f, 0f));
phi_6266_ = _e500;
if _e495 {
param_209 = _e500;
param_210 = _e487;
let _e501 = worldColour_f((&param_209), (&param_210));
phi_6266_ = _e501;
}
let _e503 = phi_6266_;
param_211 = _e503;
let _e505 = given.uHue;
param_212 = _e505;
let _e506 = hueShift_f((&param_211), (&param_212));
param_213 = _e506;
let _e507 = grade_f((&param_213));
let _e509 = given.uTime;
param_214 = (_e481 + vec2((fract(_e509) * 91.7f)));
let _e514 = hash21_f((&param_214));
let _e519 = clamp((_e507 + vec3(((_e514 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e519.x, _e519.y, _e519.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
