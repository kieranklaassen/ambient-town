const table_0: array<vec2<f32>, 4> = array<vec2<f32>, 4>(vec2<f32>(-9f, 0.2f), vec2<f32>(0.2f, 0.36f), vec2<f32>(0.56f, 9f), vec2<f32>(0.36f, 0.56f));
const table_1: array<vec3<f32>, 4> = array<vec3<f32>, 4>(vec3<f32>(0.02f, 0.18f, 0.14f), vec3<f32>(0.2f, 0.08f, 0.075f), vec3<f32>(0.56f, 0.05f, 0.048f), vec3<f32>(0.36f, 0.0667f, 0.06f));
const table_2: array<f32, 5> = array<f32, 5>(2f, 3f, 6f, 4f, 1f);
const table_3: array<f32, 5> = array<f32, 5>(0.42f, 0.34f, 0.2f, 0.34f, 0.36f);
const table_4: array<f32, 5> = array<f32, 5>(-1.18f, -2.22f, 0f, 2.05f, 0.86f);
const table_5: array<f32, 5> = array<f32, 5>(0.46f, 0.86f, 1f, 0.6f, 0.72f);
const table_6: array<f32, 5> = array<f32, 5>(2.3f, 1.55f, 1.42f, 1.92f, 1.05f);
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
var<private> hrAll: i32;
@group(0) @binding(0)
var<storage> given: U;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> hrM: f32;
var<private> hrE: f32;
var<private> hrS: f32;
var<private> hrB: f32;
var<private> hrP: f32;
var<private> hrN: f32;
var<private> hrW: f32;
var<private> hrH: f32;
var<private> hrD: f32;
var<private> hrK: f32;
var<private> hrC: f32;
var<private> hrF: f32;
var<private> hrRod: array<vec4<f32>, 9>;
var<private> hrLamp: vec3<f32>;
var<private> hrDeep: array<f32, 9>;
var<private> hrAmp: array<f32, 4>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e424 = (*p);
(*p) = fract((_e424 * vec2<f32>(105.354f, 406.228f)));
let _e427 = (*p);
let _e428 = (*p);
let _e431 = (*p);
(*p) = (_e431 + vec2(dot(_e427, (_e428 + vec2<f32>(47.04f, 47.04f)))));
let _e435 = (*p)[0u];
let _e437 = (*p)[1u];
return fract((_e435 * _e437));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e424 = (*c);
let _e432 = (*c)[2u];
let _e436 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e424.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e436)) * _e432);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e426 = (*c_1);
let _e431 = (*c_1);
let _e437 = (*c_1)[2u];
let _e439 = (*c_1)[1u];
let _e442 = mix(vec4<f32>(_e426.z, _e426.y, -1f, 0.6666667f), vec4<f32>(_e431.y, _e431.z, 0f, -0.33333334f), vec4(step(_e437, _e439)));
q = _e442;
let _e445 = (*c_1)[0u];
let _e450 = (*c_1)[0u];
let _e455 = q[0u];
let _e456 = (*c_1)[0u];
r = mix(vec4<f32>(_e442.x, _e442.y, _e442.w, _e445), vec4<f32>(_e450, _e442.y, _e442.z, _e442.x), vec4(step(_e455, _e456)));
let _e461 = r[0u];
let _e463 = r[3u];
let _e465 = r[1u];
let _e467 = (_e461 - min(_e463, _e465));
let _e469 = r[2u];
let _e470 = r[3u];
let _e471 = r[1u];
let _e478 = r[0u];
let _e481 = r[0u];
return vec3<f32>(abs((_e469 + ((_e470 - _e471) / ((6f * _e467) + 0.000001f)))), (_e467 / (_e478 + 0.000001f)), _e481);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_6486_: bool;
let _e428 = given.uCalm;
let _e429 = (_e428 <= 0f);
phi_6486_ = _e429;
if _e429 {
let _e431 = given.uPull;
phi_6486_ = (_e431 <= 0f);
}
let _e434 = phi_6486_;
if _e434 {
let _e435 = (*c_2);
return _e435;
}
let _e436 = (*c_2);
param = _e436;
let _e437 = gradeToHsv_f((&param));
h = _e437;
let _e439 = given.uArcMid;
let _e441 = given.uArcWide;
let _e443 = h[0u];
let _e451 = h[1u];
let _e454 = h[2u];
param_1 = vec3<f32>(fract((_e439 + (_e441 * sin((6.2831855f * (_e443 - 0.32f)))))), (_e451 * 0.9f), _e454);
let _e456 = gradeToRgb_f((&param_1));
let _e457 = (*c_2);
let _e459 = given.uPull;
(*c_2) = mix(_e457, _e456, vec3(_e459));
let _e462 = (*c_2);
let _e464 = (*c_2);
(*c_2) = mix(_e464, vec3(dot(_e462, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e428));
let _e468 = min(_e428, 0.5f);
let _e469 = (*c_2);
return ((_e469 * (1f - (0.2f * _e468))) + vec3((0.024f * _e468)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e425 = (*turn);
let _e426 = (_e425 * 6.2831855f);
let _e427 = cos(_e426);
let _e428 = (*c_3);
let _e430 = (*c_3);
let _e435 = (*c_3);
return (((_e428 * _e427) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e430) * sin(_e426))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e435)) * (1f - _e427)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e424 = (*c_4);
return dot(_e424, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_7333_: f32;
var phi_7334_: vec3<f32>;
var phi_7335_: f32;
let _e428 = (*c_5);
let _e432 = given.uTouch[0u];
(*c_5) = (min(_e428, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e432)));
let _e436 = (*c_5);
let _e439 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e436, vec3((1f + (select(1.1f, 0.7f, (_e439 < 0f)) * _e439)))), vec3<f32>(0f, 0f, 0f));
let _e447 = (*c_5);
param_2 = _e447;
let _e448 = worldLight_f((&param_2));
let _e451 = given.uTouch[3u];
phi_7333_ = _e448;
if (_e451 > 0f) {
let _e453 = (*c_5);
(*c_5) = max((_e453 + vec3((_e451 * (1f - (2f * min(_e448, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e461 = (*c_5);
param_3 = _e461;
let _e462 = worldLight_f((&param_3));
phi_7333_ = _e462;
}
let _e464 = phi_7333_;
let _e466 = given.uToned;
if (_e466 > 0f) {
let _e468 = clamp(_e464, 0f, 1f);
if (_e468 < 0.5f) {
let _e472 = given.uTones[0i];
let _e475 = given.uTones[1i];
phi_7334_ = mix(_e472, _e475, vec3(smoothstep(0f, 0.5f, _e468)));
} else {
let _e481 = given.uTones[1i];
let _e484 = given.uTones[2i];
phi_7334_ = mix(_e481, _e484, vec3(smoothstep(0.5f, 1f, _e468)));
}
let _e489 = phi_7334_;
let _e490 = (*c_5);
(*c_5) = mix(_e490, _e489, vec3(_e466));
}
let _e493 = (*c_5);
param_4 = _e493;
let _e494 = worldLight_f((&param_4));
let _e496 = (*c_5);
let _e499 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e494), _e496, vec3((1f + (select(1.2f, 1f, (_e499 < 0f)) * _e499)))), vec3<f32>(0f, 0f, 0f));
let _e509 = given.uMist[3u];
if (_e509 > 0f) {
let _e512 = (*p_1)[1u];
let _e514 = clamp((0.5f + _e512), 0f, 1f);
let _e516 = given.uMistFrom;
if (_e516 < 0f) {
phi_7335_ = mix(1f, (1f - _e514), -(_e516));
} else {
phi_7335_ = mix(1f, _e514, _e516);
}
let _e523 = phi_7335_;
let _e524 = (*c_5);
let _e526 = given.uMist;
(*c_5) = mix(_e524, _e526.xyz, vec3(clamp((_e509 * mix(1f, (1.4f * _e523), abs(_e516))), 0f, 1f)));
}
let _e535 = (*c_5);
let _e537 = given.uEdge;
let _e538 = (*p_1);
return (_e535 * (1f - (_e537 * smoothstep(0.3f, 1.05f, length((_e538 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e424 = (*light);
(*light) = max(_e424, vec3<f32>(0f, 0f, 0f));
let _e426 = (*light);
let _e427 = (*light);
let _e431 = (*light);
(*light) = ((_e426 * (vec3<f32>(1f, 1f, 1f) + (_e427 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e431));
let _e434 = (*light);
return pow(_e434, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn hrUp_f(w: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e425 = (*w);
let _e427 = (*w);
let _e428 = (*x);
return smoothstep(-(_e425), _e427, _e428);
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e429 = (*p_2);
let _e430 = floor(_e429);
let _e431 = (*p_2);
let _e432 = fract(_e431);
f = ((_e432 * _e432) * (vec2<f32>(3f, 3f) - (_e432 * 2f)));
param_5 = _e430;
let _e437 = hash21_f((&param_5));
param_6 = (_e430 + vec2<f32>(1f, 0f));
let _e439 = hash21_f((&param_6));
let _e441 = f[0u];
param_7 = (_e430 + vec2<f32>(0f, 1f));
let _e444 = hash21_f((&param_7));
param_8 = (_e430 + vec2<f32>(1f, 1f));
let _e446 = hash21_f((&param_8));
let _e447 = f[0u];
let _e450 = f[1u];
return mix(mix(_e437, _e439, _e441), mix(_e444, _e446, _e447), _e450);
}
fn hrBody_f(was: ptr<function, vec4<f32>>, side: ptr<function, f32>, z: ptr<function, f32>, along: ptr<function, f32>, A: ptr<function, f32>, w_1: ptr<function, f32>, bead: ptr<function, vec2<f32>>, bw: ptr<function, f32>, n: ptr<function, vec3<f32>>, L: ptr<function, vec3<f32>>, V: ptr<function, vec3<f32>>, hue: ptr<function, vec3<f32>>, lamp: ptr<function, vec3<f32>>, fill: ptr<function, vec3<f32>>, loud: ptr<function, f32>, turn_1: ptr<function, f32>) -> vec4<f32> {
var m: vec3<f32>;
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: f32;
var param_12: f32;
var thr: vec2<f32>;
var phi_6659_: i32;
var phi_6663_: vec3<f32>;
var phi_6665_: f32;
var phi_6667_: f32;
var phi_6660_: i32;
var phi_6661_: f32;
let _e445 = (*side);
let _e448 = hrB;
let _e450 = (step(abs(_e445), 0.999f) * (1f - _e448));
let _e451 = hrP;
if (_e451 > 0f) {
let _e453 = (*was);
let _e454 = (*hue);
let _e455 = (*hue);
let _e458 = (*z);
let _e461 = (((_e454 * _e455) * 0.55f) * (0.35f + (0.65f * _e458)));
let _e463 = (*was)[3u];
let _e465 = (*was)[3u];
let _e468 = hrD;
let _e478 = hrP;
let _e480 = hrF;
(*was) = mix(_e453, vec4<f32>(_e461.x, _e461.y, _e461.z, (1f - (((1f - _e463) * (1f - _e465)) * (1f - ((0.75f * _e468) * _e450))))), vec4(((0.85f * _e478) * (1f - _e480))));
}
let _e485 = hrN;
if (_e485 > 0f) {
let _e487 = (*was);
let _e489 = (*was);
let _e492 = (*hue);
let _e493 = (*loud);
let _e497 = (*side);
let _e499 = (*side);
let _e504 = hrN;
let _e506 = mix(_e487.xyz, ((_e489.xyz * 0.3f) + ((_e492 * (0.25f + (1.3f * _e493))) * (0.5f + ((0.9f * _e497) * _e499)))), vec3(_e504));
(*was)[0u] = _e506.x;
(*was)[1u] = _e506.y;
(*was)[2u] = _e506.z;
}
let _e513 = (*bead);
let _e514 = (*bead);
let _e515 = dot(_e513, _e514);
let _e518 = sqrt(max((1f - _e515), 0f));
let _e519 = hrS;
let _e521 = hrB;
if ((_e519 > 0f) || (_e521 > 0f)) {
let _e524 = (*hue);
let _e525 = (*hue);
let _e529 = hrD;
let _e530 = hrB;
phi_6659_ = 0i;
loop {
let _e537 = phi_6659_;
if (_e537 < 2i) {
let _e539 = (_e537 == 0i);
let _e540 = hrS;
let _e541 = hrB;
let _e542 = select(_e541, _e540, _e539);
let _e543 = (*z);
let _e544 = select(_e518, _e543, _e539);
if (_e542 <= 0f) {
continue;
}
if _e539 {
let _e546 = (*n);
phi_6663_ = _e546;
} else {
let _e547 = (*bead);
phi_6663_ = normalize(vec3<f32>(_e547.x, _e547.y, (_e518 + 0.02f)));
}
let _e554 = phi_6663_;
m = _e554;
if _e539 {
let _e555 = (*along);
let _e557 = (*along);
let _e559 = (*side);
param_9 = vec2<f32>((_e557 * 40f), (_e559 * 2f));
let _e562 = noise_f((&param_9));
phi_6665_ = (0.96f + (0.08f * sin(((_e555 * 260f) + (3f * _e562)))));
} else {
let _e568 = (*bead);
let _e570 = (*along);
param_10 = ((_e568 * 3f) + vec2((_e570 * 9f)));
let _e574 = noise_f((&param_10));
phi_6665_ = (0.85f + (0.3f * _e574));
}
let _e578 = phi_6665_;
let _e579 = (mix(vec3<f32>(0.72f, 0.69f, 0.65f), (((_e524 * _e525) * 1.1f) + vec3<f32>(0.02f, 0.02f, 0.02f)), vec3((0.35f + (0.6f * max(_e529, _e530))))) * _e578);
let _e580 = (*L);
let _e581 = (*V);
let _e587 = (*lamp);
let _e588 = (*L);
let _e594 = (*loud);
let _e598 = (*fill);
let _e600 = m[1u];
let _e606 = (*lamp);
let _e610 = (*fill);
let _e615 = (*hue);
let _e617 = hrN;
let _e619 = (*loud);
let _e626 = ((((_e579 * (((_e587 * clamp(((dot(_e554, _e588) * 0.8f) + 0.2f), 0f, 1f)) * (1.1f + (0.5f * _e594))) + (_e598 * (0.7f + (0.5f * _e600))))) + ((_e606 * pow(clamp(dot(_e554, normalize((_e580 + _e581))), 0f, 1f), 50f)) * 0.5f)) + ((_e610 * (1f - _e544)) * 0.5f)) + ((((_e579 * _e615) * _e617) * (0.12f + (0.9f * _e619))) * (0.4f + (0.6f * _e544))));
let _e627 = (*was);
if _e539 {
let _e628 = (*side);
let _e630 = (*A);
let _e632 = (*A);
let _e634 = (*w_1);
let _e636 = (*w_1);
param_11 = _e636;
param_12 = (((abs(_e628) * _e630) - _e632) + _e634);
let _e637 = hrUp_f((&param_11), (&param_12));
phi_6667_ = (1f - _e637);
} else {
let _e639 = (*bw);
let _e641 = (*bw);
phi_6667_ = (1f - smoothstep((1f - _e639), (1f + _e641), sqrt(_e515)));
}
let _e647 = phi_6667_;
(*was) = mix(_e627, vec4<f32>(_e626.x, _e626.y, _e626.z, _e647), vec4(_e542));
continue;
} else {
break;
}
continuing {
phi_6659_ = (_e537 + 1i);
}
}
}
let _e655 = hrC;
if (_e655 > 0f) {
let _e657 = (*side);
let _e658 = asin(_e657);
let _e659 = (*w_1);
let _e661 = (0.0024f + (_e659 * 0.7f));
thr = vec2<f32>(0f, 0f);
phi_6660_ = 0i;
loop {
let _e663 = phi_6660_;
if (_e663 < 2i) {
let _e665 = (_e663 == 0i);
if _e665 {
phi_6661_ = _e658;
} else {
phi_6661_ = (3.1415927f - _e658);
}
let _e668 = phi_6661_;
let _e671 = (*turn_1);
let _e674 = (fract(((_e668 * 3.5014086f) + _e671)) - 0.5f);
let _e677 = (*A);
let _e679 = (*z);
let _e682 = (*along);
let _e688 = (*A);
let _e690 = (*z);
let _e693 = (*w_1);
let _e695 = (*w_1);
let _e700 = (*w_1);
let _e702 = (*w_1);
thr[_e663] = max((1f - smoothstep((_e661 - _e693), (_e661 + _e695), abs((((_e674 * 0.28559935f) * _e677) * max(_e679, 0.12f))))), (0.8f * (1f - smoothstep((_e661 - _e700), (_e661 + _e702), abs((((fract((_e682 * 5.882353f)) - 0.5f) * 0.17f) + ((select(0.05f, -0.05f, _e665) * _e688) * _e690)))))));
continue;
} else {
break;
}
continuing {
phi_6660_ = (_e663 + 1i);
}
}
let _e711 = (*hue);
let _e712 = hrD;
let _e717 = (*lamp);
let _e718 = (*n);
let _e719 = (*L);
let _e726 = (*fill);
let _e728 = hrN;
let _e729 = (*hue);
let _e731 = (*loud);
let _e737 = hrP;
let _e741 = (*was);
let _e743 = thr[0u];
let _e745 = (((mix(vec3<f32>(0.9f, 0.9f, 0.9f), _e711, vec3((0.35f + (0.55f * _e712)))) * (((_e717 * (0.35f + (0.65f * clamp((dot(_e718, _e719) + 0.3f), 0f, 1f)))) + _e726) + ((_e729 * _e728) * (0.3f + (1.6f * _e731))))) * (1f - (0.72f * _e737))) * mix(0.5f, 1f, _e743));
let _e746 = (*side);
let _e749 = (*w_1);
let _e750 = (*w_1);
let _e752 = (*A);
let _e757 = thr[0u];
let _e759 = thr[1u];
let _e767 = hrC;
(*was) = mix(_e741, vec4<f32>(_e745.x, _e745.y, _e745.z, ((step(abs(_e746), 0.999f) * (0.2f + (0.8f * smoothstep(_e749, (_e750 + 0.03f), _e752)))) * max(_e757, (0.6f * _e759)))), vec4(_e767));
}
let _e770 = hrK;
if (_e770 > 0f) {
let _e772 = (*was);
let _e773 = (*was);
let _e776 = (*hue);
let _e777 = (*hue);
let _e779 = (*loud);
let _e782 = ((_e773.xyz * 0.05f) + (((_e776 * _e777) * _e779) * 0.05f));
let _e784 = (*was)[3u];
let _e786 = (*was)[3u];
let _e797 = hrK;
(*was) = mix(_e772, vec4<f32>(_e782.x, _e782.y, _e782.z, (1f - (((1f - _e784) * (1f - _e786)) * (1f - (0.8f * _e450))))), vec4(_e797));
}
let _e800 = (*was);
return _e800;
}
fn hrSteel_f(k: ptr<function, i32>, much: ptr<function, f32>) -> vec3<f32> {
let _e425 = (*k);
let _e428 = given.uKind[_e425];
let _e429 = (*k);
let _e432 = given.uKind[_e429];
let _e433 = (_e428 * _e432);
let _e439 = (*much);
return mix(vec3<f32>(1f, 0.97f, 0.93f), min((_e433 / vec3(max(dot(_e433, vec3<f32>(0.3f, 0.59f, 0.11f)), 0.05f))), vec3<f32>(2f, 2f, 2f)), vec3(_e439));
}
fn hrShine_f(T: ptr<function, vec3<f32>>, L_1: ptr<function, vec3<f32>>, V_1: ptr<function, vec3<f32>>) -> vec2<f32> {
let _e426 = (*T);
(*T) = normalize(_e426);
let _e428 = (*T);
let _e429 = (*L_1);
let _e430 = dot(_e428, _e429);
let _e431 = (*T);
let _e432 = (*L_1);
let _e433 = (*V_1);
let _e436 = dot(_e431, normalize((_e432 + _e433)));
let _e445 = given.uTone;
return vec2<f32>(sqrt(max((1f - (_e430 * _e430)), 0f)), pow(max((1f - (_e436 * _e436)), 0f), mix(26f, 90f, _e445)));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_318_: bool;
var phi_325_: bool;
var phi_332_: bool;
let _e425 = (*uv)[0u];
let _e426 = (_e425 < 0f);
phi_318_ = _e426;
if !(_e426) {
let _e428 = (*uv)[0u];
phi_318_ = (_e428 > 1f);
}
let _e431 = phi_318_;
phi_325_ = _e431;
if !(_e431) {
let _e434 = (*uv)[1u];
phi_325_ = (_e434 < 0f);
}
let _e437 = phi_325_;
phi_332_ = _e437;
if !(_e437) {
let _e440 = (*uv)[1u];
phi_332_ = (_e440 > 1f);
}
let _e443 = phi_332_;
if _e443 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e444 = (*uv);
let _e445 = textureSample(uMapT, uMapS, _e444);
return _e445;
}
fn hrOver_f(x_1: ptr<function, f32>, A_1: ptr<function, f32>, r_1: ptr<function, f32>) -> f32 {
let _e426 = (*x_1);
let _e427 = (*r_1);
let _e429 = (*A_1);
let _e433 = (*x_1);
let _e434 = (*r_1);
let _e436 = (*A_1);
return ((asin(clamp(((_e426 + _e427) / _e429), -1f, 1f)) - asin(clamp(((_e433 - _e434) / _e436), -1f, 1f))) * 0.31830987f);
}
fn hrBelly_f(k_1: ptr<function, i32>, u: ptr<function, f32>) -> vec2<f32> {
var phi_7188_: f32;
var phi_4471_: bool;
var phi_7185_: vec2<f32>;
let _e432 = given.uOwn[6i];
let _e436 = exp2((_e432 * select(1.6f, 1f, (_e432 > 0f))));
phi_7188_ = 1f;
if (_e432 != 0f) {
let _e438 = (*u);
let _e439 = (*k_1);
let _e442 = table_0[_e439][0u];
let _e444 = (*k_1);
let _e447 = table_0[_e444][1u];
let _e448 = (*u);
phi_7188_ = (sqrt(clamp((min((_e438 - _e442), (_e447 - _e448)) * 14f), 0f, 1f)) * min(1f, (0.6f + (0.4f / _e436))));
}
let _e459 = phi_7188_;
let _e460 = (*u);
let _e461 = (*k_1);
let _e464 = table_1[_e461][0u];
let _e467 = (*k_1);
let _e470 = table_1[_e467][1u];
let _e472 = (((3.1415927f * (_e460 - _e464)) / _e470) * _e436);
let _e473 = sin(_e472);
let _e474 = (*k_1);
let _e477 = table_1[_e474][1u];
let _e479 = ((3.1415927f / _e477) * _e436);
let _e487 = vec2<f32>(abs(_e473), (((_e479 * cos(_e472)) * select(1f, -1f, (_e473 < 0f))) * 0.36f));
let _e488 = (*k_1);
let _e489 = (_e488 == 3i);
phi_4471_ = _e489;
if _e489 {
phi_4471_ = (_e432 == 0f);
}
let _e492 = phi_4471_;
phi_7185_ = _e487;
if _e492 {
let _e493 = (_e472 * 1.3333334f);
let _e494 = sin(_e493);
let _e505 = given.uKeys;
phi_7185_ = mix(_e487, vec2<f32>(abs(_e494), ((((_e479 * 1.333f) * cos(_e493)) * select(1f, -1f, (_e494 < 0f))) * 0.36f)), vec2((0.85f * _e505)));
}
let _e510 = phi_7185_;
let _e511 = (*k_1);
let _e513 = hrAmp[_e511];
return ((_e510 * _e513) * _e459);
}
fn hrWireAt_f(j: ptr<function, i32>) -> f32 {
let _e424 = (*j);
let _e428 = (*j);
return (f32(((_e424 + 1i) / 2i)) * select(-1f, 1f, ((_e428 - (i32(floor((f32(_e428) / f32(2i)))) * 2i)) == 1i)));
}
fn kindColour_f(k_2: ptr<function, f32>) -> vec3<f32> {
let _e424 = (*k_2);
(*k_2) = clamp(_e424, 0f, 4f);
let _e426 = (*k_2);
let _e428 = i32(floor(_e426));
let _e431 = given.uKind[_e428];
let _e436 = given.uKind[min((_e428 + 1i), 4i)];
let _e437 = (*k_2);
return mix(_e431, _e436, vec3(fract(_e437)));
}
fn hrAt_f(u_1: ptr<function, f32>) -> i32 {
var phi_7181_: i32;
var phi_7182_: i32;
let _e424 = (*u_1);
if (_e424 < 0.2f) {
phi_7182_ = 0i;
} else {
let _e426 = (*u_1);
if (_e426 < 0.36f) {
phi_7181_ = 1i;
} else {
let _e428 = (*u_1);
phi_7181_ = select(2i, 3i, (_e428 < 0.56f));
}
let _e432 = phi_7181_;
phi_7182_ = _e432;
}
let _e434 = phi_7182_;
return _e434;
}
fn hrLine_f(x_2: ptr<function, f32>) -> vec3<f32> {
var was_1: vec3<f32>;
let _e425 = (*x_2);
let _e428 = max((1f - (0.55f * _e425)), 0.2f);
let _e429 = (*x_2);
let _e432 = (*x_2);
let _e434 = (*x_2);
let _e437 = (*x_2);
was_1 = vec3<f32>(((-0.035f + (0.15f * _e429)) + ((0.03f * _e432) * _e434)), _e428, ((0.2f * (_e437 + 1.25f)) / _e428));
let _e444 = given.uOwn[4i];
if (_e444 > 0f) {
let _e446 = was_1;
let _e447 = (*x_2);
was_1 = mix(_e446, vec3<f32>(-0.01f, 1f, ((0.34f * _e447) + 0.36f)), vec3(_e444));
}
let _e453 = hrE;
let _e457 = was_1[2u];
was_1[2u] = (_e457 * (1f - (0.55f * _e453)));
let _e459 = was_1;
return _e459;
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e424 = (*a);
let _e425 = cos(_e424);
let _e426 = (*a);
let _e427 = sin(_e426);
return mat2x2<f32>(vec2<f32>(_e425, -(_e427)), vec2<f32>(_e427, _e425));
}
fn hrWire_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var lv: array<f32, 4>;
var pw: vec2<f32>;
var param_13: f32;
var d: vec2<f32>;
var param_14: vec2<f32>;
var param_15: vec2<f32>;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
var q_1: vec2<f32>;
var param_20: f32;
var ln: vec3<f32>;
var param_21: f32;
var param_22: i32;
var param_23: f32;
var param_24: i32;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: vec2<f32>;
var param_33: vec2<f32>;
var param_34: vec2<f32>;
var param_35: f32;
var param_36: f32;
var param_37: i32;
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: f32;
var b: vec2<f32>;
var param_41: i32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
var param_46: f32;
var param_47: f32;
var param_48: f32;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var s1_: vec2<f32>;
var param_52: vec3<f32>;
var param_53: vec3<f32>;
var param_54: vec3<f32>;
var s2_: vec2<f32>;
var param_55: vec3<f32>;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: i32;
var param_59: f32;
var param_60: i32;
var param_61: f32;
var made: vec4<f32>;
var param_62: f32;
var param_63: f32;
var param_64: f32;
var param_65: i32;
var param_66: f32;
var param_67: vec4<f32>;
var param_68: f32;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: vec2<f32>;
var param_74: f32;
var param_75: vec3<f32>;
var param_76: vec3<f32>;
var param_77: vec3<f32>;
var param_78: vec3<f32>;
var param_79: vec3<f32>;
var param_80: vec3<f32>;
var param_81: f32;
var param_82: f32;
var param_83: vec3<f32>;
var phi_7189_: i32;
var phi_7218_: f32;
var phi_7190_: i32;
var phi_7204_: f32;
var phi_7191_: f32;
var phi_7208_: vec3<f32>;
var phi_7210_: vec3<f32>;
var phi_7207_: vec3<f32>;
var phi_7202_: f32;
var phi_7197_: vec3<f32>;
var phi_7195_: f32;
var phi_7194_: i32;
var phi_7304_: f32;
var local: f32;
var phi_7252_: vec3<f32>;
var phi_7239_: f32;
var phi_7251_: vec3<f32>;
var phi_7238_: f32;
var phi_7224_: f32;
var phi_7249_: vec3<f32>;
var phi_7222_: i32;
var phi_7225_: f32;
var phi_7232_: vec3<f32>;
var phi_7281_: vec3<f32>;
var phi_7258_: vec3<f32>;
var phi_5829_: bool;
var phi_5836_: bool;
var phi_7276_: vec2<f32>;
var phi_7272_: i32;
var phi_7271_: f32;
var phi_7330_: vec3<f32>;
var phi_7329_: vec3<f32>;
var local_1: vec3<f32>;
var local_2: f32;
var local_3: vec3<f32>;
let _e508 = given.uDrone;
let _e510 = given.uPad;
let _e512 = given.uTexture;
let _e514 = given.uPhrase;
lv = array<f32, 4>(_e508, _e510, _e512, _e514);
phi_7189_ = 0i;
loop {
let _e517 = phi_7189_;
if (_e517 < 4i) {
let _e519 = f32(_e517);
let _e522 = table_1[_e517][2u];
let _e524 = lv[_e517];
let _e527 = given.uEnergy;
let _e531 = lv[_e517];
let _e537 = given.uTime;
let _e548 = given.uCue;
hrAmp[_e517] = (_e522 * (((0.025f + (((0.72f * _e524) * (0.8f + (0.4f * _e527))) / (0.35f + (0.65f * _e531)))) * (0.92f + (0.08f * sin(((_e537 * (0.27f + (0.06f * _e519))) + (_e519 * 1.9f)))))) + ((1.6f * _e548) * (1f - _e548))));
continue;
} else {
break;
}
continuing {
phi_7189_ = (_e517 + 1i);
}
}
let _e558 = given.uRes[0u];
let _e562 = given.uRes[1u];
let _e564 = (0.8f / ((0.5f * _e558) / _e562));
let _e565 = clamp(_e564, 1f, 1.5f);
let _e568 = (*p_3);
(*p_3) = (_e568 * vec2<f32>(clamp(_e564, 1f, 2.6f), _e565));
let _e570 = (_e565 / _e562);
let _e573 = given.uOwn[4i];
let _e575 = max(-(_e573), 0f);
phi_7218_ = _e570;
if (_e575 > 0f) {
let _e577 = (*p_3);
let _e579 = (1f + (0.9f * _e575));
(*p_3) = ((_e577 / vec2(_e579)) + (vec2<f32>(-0.1f, 0f) * _e575));
phi_7218_ = (_e570 / _e579);
}
let _e586 = phi_7218_;
phi_7190_ = 0i;
loop {
let _e588 = phi_7190_;
if (_e588 < 4i) {
let _e591 = hrAmp[_e588];
let _e592 = hrM;
let _e595 = hrE;
let _e599 = hrS;
hrAmp[_e588] = ((_e591 * ((1f - (0.45f * _e592)) + (0.5f * _e595))) + (0.02f * _e599));
continue;
} else {
break;
}
continuing {
phi_7190_ = (_e588 + 1i);
}
}
let _e603 = hrM;
let _e605 = select(1i, 5i, (_e603 > 0f));
let _e606 = (*p_3);
pw = _e606;
let _e607 = hrH;
if (_e607 > 0f) {
let _e609 = hrH;
param_13 = (1.2f * _e609);
let _e611 = rot_f((&param_13));
let _e612 = (*p_3);
pw = (_e611 * _e612);
}
let _e615 = given.uLoop;
let _e616 = (6.2831855f * _e615);
let _e617 = sin(_e616);
hrLamp = normalize(vec3<f32>((-0.55f + (0.3f * _e617)), 0.8f, (0.55f + (0.15f * cos(_e616)))));
let _e626 = given.uTone;
let _e628 = mix(vec3<f32>(1f, 0.74f, 0.5f), vec3<f32>(1f, 0.92f, 0.82f), vec3(_e626));
let _e630 = (*p_3)[0u];
let _e635 = given.uTime;
let _e641 = (*p_3)[1u];
d = vec2<f32>((((_e630 - 0.22f) - (0.05f * _e617)) - (0.03f * sin((_e635 * 0.05f)))), (0.72f - _e641));
let _e645 = given.uSpace;
let _e648 = d[1u];
let _e649 = max(_e648, 0f);
let _e651 = d[0u];
let _e652 = d[0u];
let _e657 = ((((_e651 * _e652) * 0.75f) + mix(0.03f, 0.07f, _e645)) + (_e649 * _e649));
let _e659 = (_e649 / sqrt(_e657));
let _e668 = given.uMic;
let _e669 = (0.15f * _e668);
let _e671 = ((((((0.46f * _e659) * _e659) * smoothstep(0.62f, 0.97f, _e659)) + 0.012f) / (_e657 + 0.12f)) * (1f + _e669));
let _e672 = (*p_3);
param_14 = (_e672 * vec2<f32>(5f, 7f));
let _e674 = noise_f((&param_14));
let _e676 = (*p_3);
param_15 = ((_e676 * vec2<f32>(19f, 27f)) + vec2<f32>(3f, 3f));
let _e679 = noise_f((&param_15));
let _e681 = ((_e674 * 0.6f) + (_e679 * 0.4f));
let _e684 = (vec3<f32>(0.15f, 0.118f, 0.096f) * (0.85f + (0.3f * _e681)));
let _e687 = given.uOwn[2i];
let _e688 = (_e687 != 0f);
let _e689 = hrD;
let _e692 = hrK;
phi_7210_ = vec3<f32>(0.075f, 0.056f, 0.045f);
phi_7207_ = _e684;
phi_7202_ = _e671;
phi_7197_ = _e628;
if ((_e688 || (_e689 > 0f)) || (_e692 > 0f)) {
let _e695 = hrN;
let _e699 = (*p_3);
let _e701 = (*p_3);
let _e703 = dot((_e699 - vec2<f32>(0.1f, 0.25f)), (_e701 - vec2<f32>(0.1f, 0.25f)));
let _e709 = hrP;
let _e710 = mix((_e671 * (1f - (0.8f * _e695))), (1f + (0.45f * exp((_e703 * -1.5f)))), _e709);
let _e711 = hrP;
let _e715 = hrN;
let _e722 = hrP;
let _e724 = mix((_e684 * (1f - (0.4f * _e715))), (vec3<f32>(0.6f, 0.585f, 0.56f) * (0.94f + (0.08f * _e681))), vec3(_e722));
let _e725 = hrN;
let _e729 = hrP;
let _e731 = mix((vec3<f32>(0.075f, 0.056f, 0.045f) * (1f - (0.6f * _e725))), vec3<f32>(0.5f, 0.48f, 0.46f), vec3(_e729));
let _e734 = given.uKind[0i];
let _e737 = given.uKind[1i];
let _e738 = (*p_3)[1u];
let _e745 = mix(_e734, _e737, vec3(clamp(((_e738 + 0.5f) + (0.3f * (_e681 - 0.5f))), 0f, 1f)));
let _e750 = hrD;
let _e753 = mix(_e724, (_e724 * (vec3<f32>(0.1f, 0.1f, 0.1f) + ((_e745 * _e745) * 2.6f))), vec3((0.9f * _e750)));
let _e757 = hrD;
let _e761 = hrK;
phi_7204_ = _e710;
if (_e761 > 0f) {
let _e763 = (*p_3);
let _e765 = ((_e763 - vec2<f32>(0.05f, -0.26f)) * vec2<f32>(0.7f, 1.75f));
let _e766 = dot(_e765, _e765);
let _e772 = hrK;
phi_7204_ = mix(_e710, (0.15f + (2.6f * exp((_e766 * -1.6f)))), _e772);
}
let _e775 = phi_7204_;
let _e776 = hrN;
phi_7208_ = _e753;
if (_e776 > 0f) {
let _e779 = pw[0u];
param_16 = _e779;
let _e780 = hrLine_f((&param_16));
let _e782 = clamp(_e780.z, 0f, 1f);
let _e784 = pw[1u];
let _e785 = pw[0u];
param_17 = _e785;
let _e786 = hrLine_f((&param_17));
let _e788 = (_e784 - _e786.x);
param_18 = _e782;
let _e789 = hrAt_f((&param_18));
let _e790 = hrN;
if (_e782 < 0.2f) {
phi_7191_ = 0f;
} else {
phi_7191_ = (_e782 * 3f);
}
let _e795 = phi_7191_;
param_19 = _e795;
let _e796 = kindColour_f((&param_19));
let _e799 = lv[_e789];
phi_7208_ = (_e753 + (((_e796 * (_e790 * 0.12f)) * (0.15f + _e799)) * exp(((-(_e788) * _e788) * 14f))));
}
let _e809 = phi_7208_;
phi_7210_ = mix(_e731, (_e731 * (vec3<f32>(0.15f, 0.15f, 0.15f) + (_e745 * 1.4f))), vec3((0.9f * _e757)));
phi_7207_ = _e809;
phi_7202_ = _e775;
phi_7197_ = mix(_e628, vec3<f32>(1.05f, 1.02f, 0.97f), vec3((0.8f * _e711)));
}
let _e811 = phi_7210_;
let _e813 = phi_7207_;
let _e815 = phi_7202_;
let _e817 = phi_7197_;
let _e818 = pw;
let _e819 = hrH;
param_20 = (1.2f * _e819);
let _e821 = rot_f((&param_20));
q_1 = ((_e818 - (_e821 * vec2<f32>((0.05f - (0.03f * _e617)), -0.17f))) * vec2<f32>(0.89285713f, 0.89285713f));
let _e829 = q_1[0u];
param_21 = _e829;
let _e830 = hrLine_f((&param_21));
ln = _e830;
let _e832 = q_1[1u];
let _e834 = ln[0u];
let _e838 = given.uLow;
let _e840 = (mix(0.01f, 0.026f, _e645) + (0.012f * _e838));
phi_7195_ = 0f;
phi_7194_ = 0i;
loop {
let _e842 = phi_7195_;
let _e844 = phi_7194_;
local = _e842;
if (_e844 < _e605) {
param_22 = _e844;
let _e846 = hrWireAt_f((&param_22));
let _e848 = ln[2u];
let _e849 = (0.19f * _e846);
param_23 = (_e848 + _e849);
let _e851 = hrAt_f((&param_23));
let _e852 = ln[2u];
param_24 = _e851;
param_25 = (_e852 + _e849);
let _e854 = hrBelly_f((&param_24), (&param_25));
let _e857 = ln[1u];
let _e859 = (_e840 * 0.5f);
let _e860 = ((_e854.x * _e857) + _e859);
let _e862 = hrM;
let _e864 = ln[1u];
let _e866 = ((_e832 - _e834) - (((0.2f * _e846) * _e862) * _e864));
param_26 = _e866;
param_27 = _e860;
param_28 = (_e840 * 0.6f);
let _e868 = hrOver_f((&param_26), (&param_27), (&param_28));
param_29 = _e866;
param_30 = (_e860 + _e859);
param_31 = _e840;
let _e870 = hrOver_f((&param_29), (&param_30), (&param_31));
let _e874 = (_e842 + (0.6f * (_e868 + (_e870 * 0.7f))));
let _e877 = given.uOwn[1i];
phi_7304_ = _e874;
if (_e877 != 0f) {
phi_7304_ = (_e874 + ((abs(_e877) * 0.8f) * (1f - smoothstep((_e860 - _e840), (_e860 + _e840), abs(_e866)))));
}
let _e889 = phi_7304_;
local_2 = _e889;
continue;
} else {
break;
}
continuing {
let _e1478 = local_2;
phi_7195_ = _e1478;
phi_7194_ = (_e844 + 1i);
}
}
let _e891 = hrN;
let _e893 = hrK;
let _e896 = hrB;
let _e901 = local;
let _e902 = (_e901 * (((1f - _e891) * (1f - _e893)) * (1f - (0.6f * _e896))));
let _e905 = given.uLevel;
let _e916 = (_e813 * (((_e817 * _e815) * (0.85f + (0.25f * _e905))) * (1f - (0.75f * (1f - exp((_e902 * -2.2f)))))));
let _e917 = (*p_3)[0u];
let _e920 = (*p_3)[1u];
let _e921 = ((-0.335f - (0.035f * _e917)) - _e920);
let _e922 = d[0u];
let _e924 = vec2<f32>(_e922, (_e921 - 0.07f));
let _e926 = dot(_e924, _e924);
let _e930 = hrN;
let _e934 = hrP;
let _e938 = (*p_3)[0u];
let _e942 = (_e921 * 34f);
param_32 = vec2<f32>(((_e938 * 2f) + (_e921 * 1.2f)), _e942);
let _e944 = noise_f((&param_32));
let _e948 = max(_e921, 0f);
let _e960 = max(-(_e921), 0f);
let _e970 = hrW;
phi_7251_ = (mix((_e916 * (1f - (0.45f * exp((_e960 * -11f))))), ((((_e811 * _e817) * ((0.06f + (exp((_e926 * -7f)) * (1f - _e930))) + (0.9f * _e934))) * (0.6f + (0.5f * _e944))) * (0.75f - (0.5f * exp((_e948 * -22f))))), vec3(smoothstep((_e586 * -1.5f), (_e586 * 1.5f), _e921))) + vec3<f32>(0.005f, 0.006f, 0.009f));
phi_7238_ = 1f;
if (_e970 > 0f) {
let _e972 = (*p_3)[0u];
param_33 = vec2<f32>(((_e972 * 5f) + (_e635 * 0.1f)), (_e942 - (_e635 * 0.2f)));
let _e979 = noise_f((&param_33));
let _e980 = (*p_3)[0u];
param_34 = vec2<f32>(((_e980 * 13f) - (_e635 * 0.12f)), ((_e921 * 80f) + (_e635 * 0.15f)));
let _e988 = noise_f((&param_34));
let _e991 = ((_e979 + (0.5f * _e988)) - 0.75f);
let _e992 = hrW;
let _e994 = (_e921 + (0.14f * _e992));
if (_e994 > 0f) {
let _e996 = smoothstep(0f, 0.25f, _e994);
let _e1006 = (*p_3)[1u];
pw[1u] = ((_e1006 + (2f * _e994)) + ((0.03f * _e991) * _e996));
let _e1013 = hrH;
if (_e1013 > 0f) {
let _e1015 = hrH;
param_35 = (1.2f * _e1015);
let _e1017 = rot_f((&param_35));
let _e1018 = pw;
pw = (_e1017 * _e1018);
}
let _e1020 = hrW;
phi_7252_ = ((mix((_e916 * 0.62f), (_e916 * 0.3f), vec3(_e996)) * (1f + ((0.2f * _e991) * _e996))) + vec3<f32>(0.005f, 0.006f, 0.009f));
phi_7239_ = (0.6f * _e1020);
} else {
phi_7252_ = ((_e916 * (1f - (0.45f * exp((_e994 * 11f))))) + vec3<f32>(0.005f, 0.006f, 0.009f));
phi_7239_ = 1f;
}
let _e1029 = phi_7252_;
let _e1031 = phi_7239_;
phi_7251_ = _e1029;
phi_7238_ = _e1031;
}
let _e1033 = phi_7251_;
let _e1035 = phi_7238_;
let _e1036 = pw;
(*p_3) = _e1036;
let _e1037 = (*p_3)[0u];
param_36 = _e1037;
let _e1038 = hrLine_f((&param_36));
ln = _e1038;
let _e1039 = (*p_3)[0u];
let _e1041 = (0.15f + (0.06f * _e1039));
phi_7224_ = _e1041;
if (_e573 > 0f) {
phi_7224_ = (_e1041 * (1f - _e573));
}
let _e1046 = phi_7224_;
phi_7249_ = _e1033;
phi_7222_ = 0i;
loop {
let _e1048 = phi_7249_;
let _e1050 = phi_7222_;
local_1 = _e1048;
if (_e1050 < _e605) {
param_37 = _e1050;
let _e1052 = hrWireAt_f((&param_37));
let _e1053 = (_e1050 > 0i);
let _e1054 = hrM;
if (_e1053 && (_e1054 <= 0f)) {
break;
}
let _e1057 = (*p_3)[1u];
let _e1058 = ln[0u];
let _e1061 = hrM;
let _e1064 = ln[1u];
let _e1070 = (((_e1057 - _e1058) - (((0.2f * _e1052) * _e1061) * _e1064)) / sqrt((1f + (_e1046 * _e1046))));
let _e1072 = ln[2u];
let _e1074 = hrM;
let _e1076 = (_e1072 + ((0.19f * _e1052) * _e1074));
let _e1077 = ln[1u];
if _e1053 {
let _e1078 = hrM;
phi_7225_ = smoothstep(0f, 0.3f, _e1078);
} else {
phi_7225_ = 1f;
}
let _e1081 = phi_7225_;
let _e1082 = abs(_e1070);
phi_7329_ = _e1048;
if (_e1082 < 0.5f) {
let _e1085 = max((0.0032f * _e1077), _e586);
let _e1086 = (*p_3)[0u];
let _e1089 = (*p_3)[0u];
let _e1096 = ((0.5f + (0.7f * exp((((0.2f - _e1086) * (_e1089 - 0.2f)) * 2.2f)))) + _e669);
if (_e1076 < 1f) {
param_38 = vec2<f32>(_e1076, 0.3f);
let _e1099 = piece_f((&param_38));
param_39 = vec2<f32>(_e1076, 0.7f);
let _e1102 = piece_f((&param_39));
phi_7232_ = ((_e1099.xyz + _e1102.xyz) * 0.5f);
} else {
phi_7232_ = vec3<f32>(0f, 0f, 0f);
}
let _e1107 = phi_7232_;
let _e1109 = given.uHits;
let _e1113 = (_e1076 - (0.12f + (0.95f * (1f - _e1109))));
param_40 = _e1076;
let _e1118 = hrAt_f((&param_40));
param_41 = _e1118;
param_42 = _e1076;
let _e1119 = hrBelly_f((&param_41), (&param_42));
b = _e1119;
let _e1120 = (_e1109 * exp(((-(_e1113) * _e1113) * 420f)));
let _e1122 = b[0u];
b[0u] = ((_e1122 + (0.065f * _e1120)) * _e1077);
let _e1126 = b[0u];
let _e1127 = max(_e1126, _e586);
let _e1128 = hrF;
phi_7281_ = _e1048;
if (_e1128 > 0f) {
let _e1131 = max((_e1082 - _e1127), 0f);
let _e1132 = hrF;
let _e1135 = hrK;
let _e1138 = hrP;
let _e1144 = table_0[_e1118][0u];
let _e1148 = table_0[_e1118][1u];
let _e1156 = given.uKind[_e1118];
let _e1160 = lv[_e1118];
phi_7281_ = (_e1048 + ((((_e1156 * (((((_e1132 * _e1081) * _e1035) * (1f - _e1135)) * (1f - (0.6f * _e1138))) * clamp((min((_e1076 - _e1144), (_e1148 - _e1076)) * 20f), 0f, 1f))) * _e817) * ((0.06f + (0.5f * _e1160)) + (0.5f * _e1120))) * ((exp((_e1131 * -12f)) * 0.4f) + (exp((_e1131 * -45f)) * 0.5f))));
}
let _e1177 = phi_7281_;
let _e1179 = hrB;
phi_7330_ = _e1177;
if (_e1082 < ((_e1127 + _e1085) + (0.02f * _e1179))) {
let _e1184 = clamp((_e1070 / _e1127), -1f, 1f);
let _e1187 = sqrt((1f - (_e1184 * _e1184)));
let _e1188 = (_e1118 * 3i);
let _e1192 = given.uBands[(1i + _e1188)];
param_43 = _e1070;
param_44 = _e1127;
param_45 = _e1085;
let _e1193 = hrOver_f((&param_43), (&param_44), (&param_45));
param_46 = _e1070;
param_47 = max((_e1127 * (0.3f + (0.5f * _e1192))), _e586);
param_48 = _e1085;
let _e1198 = hrOver_f((&param_46), (&param_47), (&param_48));
let _e1203 = given.uBands[(2i + _e1188)];
param_49 = _e1070;
param_50 = max((_e1127 * (0.62f + (0.2f * _e1203))), _e586);
param_51 = _e1085;
let _e1208 = hrOver_f((&param_49), (&param_50), (&param_51));
let _e1211 = (_e1127 / _e1085);
let _e1216 = (_e1193 + (((0.3f * _e1198) + (0.25f * _e1208)) * clamp(((_e1211 * 0.2f) - 0.1f), 0f, 1f)));
let _e1231 = b[1u];
let _e1234 = b[1u];
param_52 = vec3<f32>(1f, ((_e1231 * _e1184) + 0.06f), ((_e1234 * _e1187) - 0.25f));
let _e1238 = hrLamp;
param_53 = _e1238;
param_54 = vec3<f32>(-0.19611613f, 0f, 0.9805807f);
let _e1239 = hrShine_f((&param_52), (&param_53), (&param_54));
s1_ = _e1239;
let _e1240 = b[1u];
let _e1243 = b[1u];
param_55 = vec3<f32>(1f, ((_e1240 * _e1184) + 0.06f), ((-(_e1243) * _e1187) - 0.25f));
let _e1248 = hrLamp;
param_56 = _e1248;
param_57 = vec3<f32>(-0.19611613f, 0f, 0.9805807f);
let _e1249 = hrShine_f((&param_55), (&param_56), (&param_57));
s2_ = _e1249;
let _e1251 = lv[_e1118];
param_58 = _e1118;
param_59 = (0.06f + (0.34f * sqrt(_e1251)));
let _e1255 = hrSteel_f((&param_58), (&param_59));
param_60 = 4i;
param_61 = 0.5f;
let _e1256 = hrSteel_f((&param_60), (&param_61));
let _e1260 = mix(_e1255, _e1256, vec3(clamp((_e1120 * 1.3f), 0f, 1f)));
let _e1261 = hrD;
phi_7258_ = _e1260;
if (_e1261 > 0f) {
let _e1265 = given.uKind[_e1118];
let _e1267 = hrD;
phi_7258_ = mix(_e1260, (_e1265 * 1.15f), vec3(_e1267));
}
let _e1271 = phi_7258_;
let _e1274 = given.uCue;
let _e1275 = ((2f * _e1120) + _e1274);
let _e1281 = exp(((-(_e1127) * _e1127) / ((_e1085 * _e1085) * 5f)));
let _e1284 = s1_[0u];
let _e1285 = s1_[0u];
let _e1288 = s2_[0u];
let _e1289 = s2_[0u];
let _e1293 = clamp(_e1184, 0f, 1f);
let _e1307 = s1_[1u];
let _e1309 = s2_[1u];
let _e1319 = (((_e817 * _e1096) * (((_e1271 * (((0.5f * ((_e1284 * _e1285) + (_e1288 * _e1289))) + ((1.2f * _e1293) * _e1293)) + (0.5f * _e1275))) * (1f - (0.5f * _e1281))) + (((mix(_e1271, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.6f, 0.6f, 0.6f)) * (2f + _e1275)) * (_e1307 + (0.6f * _e1309))) * (1f - (0.6f * _e1281))))) + (_e1107 * 0.45f));
made = vec4<f32>(_e1319.x, _e1319.y, _e1319.z, (((1f - exp((_e1216 * -2.4f))) * 0.97f) * mix(1f, (0.25f + ((0.75f * _e1184) * _e1184)), clamp(((_e1211 * 0.15f) - 0.2f), 0f, 1f))));
let _e1326 = given.uOwn[1i];
let _e1327 = (_e1326 != 0f);
phi_5829_ = _e1327;
if !(_e1327) {
let _e1331 = given.uOwn[7i];
phi_5829_ = (_e1331 != 0f);
}
let _e1334 = phi_5829_;
phi_5836_ = _e1334;
if !(_e1334) {
phi_5836_ = _e688;
}
let _e1337 = phi_5836_;
let _e1338 = hrK;
if (_e1337 || (_e1338 > 0f)) {
let _e1341 = hrF;
if (_e1341 > 0f) {
let _e1343 = made;
let _e1346 = lv[_e1118];
let _e1353 = hrF;
let _e1355 = mix(_e1343.xyz, (((_e1271 * _e817) * (0.4f + (1.1f * _e1346))) * (0.5f + (0.5f * _e1187))), vec3(_e1353));
made[0u] = _e1355.x;
made[1u] = _e1355.y;
made[2u] = _e1355.z;
let _e1363 = made[3u];
let _e1373 = hrF;
made[3u] = mix(_e1363, ((((0.8f * _e1187) * _e1187) * clamp((_e1127 * 18f), 0f, 1f)) * (1f - smoothstep(-(_e586), _e586, (_e1082 - _e1127)))), _e1373);
}
let _e1375 = b[1u];
let _e1381 = (*p_3)[0u];
param_62 = (_e1381 + 0.01f);
let _e1383 = hrLine_f((&param_62));
let _e1385 = (*p_3)[0u];
param_63 = _e1385;
let _e1386 = hrLine_f((&param_63));
let _e1391 = mix(1f, 1.7f, max(_e573, 0f));
let _e1392 = (0.0125f * _e1391);
let _e1393 = hrB;
phi_7276_ = vec2<f32>(2f, 2f);
phi_7272_ = _e1118;
phi_7271_ = 0.1f;
if (_e1393 > 0f) {
let _e1395 = (_e1076 / _e1392);
let _e1398 = ((floor(_e1395) + 0.5f) * _e1392);
param_64 = _e1398;
let _e1399 = hrAt_f((&param_64));
param_65 = _e1399;
param_66 = _e1398;
let _e1400 = hrBelly_f((&param_65), (&param_66));
let _e1405 = (_e1077 * (_e1400.x + 0.014f));
phi_7276_ = vec2<f32>(((fract(_e1395) - 0.5f) * 2f), (_e1070 / _e1405));
phi_7272_ = _e1399;
phi_7271_ = _e1405;
}
let _e1412 = phi_7276_;
let _e1414 = phi_7272_;
let _e1416 = phi_7271_;
let _e1417 = (*p_3)[0u];
let _e1423 = hrLamp;
let _e1427 = hrP;
let _e1431 = hrK;
let _e1435 = hrP;
let _e1439 = lv[_e1414];
let _e1444 = made;
param_67 = _e1444;
param_68 = _e1184;
param_69 = _e1187;
param_70 = (_e1417 * 1.2f);
param_71 = _e1127;
param_72 = _e586;
param_73 = _e1412;
param_74 = (_e586 / min(_e1416, ((_e1391 * 0.00625f) / ((_e1383.z - _e1386.z) * 100f))));
param_75 = normalize(vec3<f32>((_e1375 * -0.6f), _e1184, (_e1187 + 0.02f)));
param_76 = normalize((_e1423 + vec3<f32>(0f, 0f, 0.25f)));
param_77 = vec3<f32>(-0.19611613f, 0f, 0.9805807f);
let _e1447 = given.uKind[_e1414];
param_78 = _e1447;
param_79 = ((_e817 * ((_e1096 * 0.8f) + (0.6f * _e1427))) * (1f - (0.8f * _e1431)));
param_80 = mix(vec3<f32>(0.05f, 0.06f, 0.08f), vec3<f32>(0.4f, 0.4f, 0.4f), vec3(_e1435));
param_81 = (_e1439 + (3f * _e1120));
param_82 = ((_e635 * 0.12f) + _e1052);
let _e1448 = hrBody_f((&param_67), (&param_68), (&param_69), (&param_70), (&param_71), (&param_72), (&param_73), (&param_74), (&param_75), (&param_76), (&param_77), (&param_78), (&param_79), (&param_80), (&param_81), (&param_82));
made = _e1448;
}
let _e1449 = made;
let _e1452 = made[3u];
phi_7330_ = mix(_e1177, _e1449.xyz, vec3(((_e1452 * _e1035) * _e1081)));
}
let _e1458 = phi_7330_;
phi_7329_ = _e1458;
}
let _e1460 = phi_7329_;
local_3 = _e1460;
continue;
} else {
break;
}
continuing {
let _e1489 = local_3;
phi_7249_ = _e1489;
phi_7222_ = (_e1050 + 1i);
}
}
let _e1463 = local_1;
param_83 = (_e1463 * 1.5f);
let _e1465 = screenOf_f((&param_83));
return _e1465;
}
fn band_f(x_3: ptr<function, f32>) -> f32 {
let _e424 = (*x_3);
let _e426 = (clamp(_e424, 0f, 1f) * 15f);
let _e428 = i32(floor(_e426));
let _e431 = given.uBands[_e428];
let _e436 = given.uBands[min((_e428 + 1i), 15i)];
return mix(_e431, _e436, fract(_e426));
}
fn hrSpot_f(q_2: ptr<function, vec3<f32>>) -> f32 {
let _e424 = (*q_2);
let _e427 = hrLamp[0u];
let _e432 = ((_e424.xy - vec2<f32>(((_e427 * 0.22f) + 0.2f), 1.75f)) * vec2<f32>(0.62f, 1f));
let _e436 = given.uSpace;
return (0.07f + (1.1f * exp((-(dot(_e432, _e432)) * mix(0.62f, 0.36f, _e436)))));
}
fn hrMode_f(n_1: ptr<function, f32>, s: ptr<function, f32>) -> vec2<f32> {
let _e425 = (*n_1);
if (_e425 < 1.5f) {
let _e427 = (*s);
let _e428 = (*s);
let _e430 = (*s);
let _e433 = (*s);
let _e435 = (*s);
let _e437 = (*s);
return (vec2<f32>(((_e427 * _e428) * (3f - _e430)), ((6f * _e433) - ((3f * _e435) * _e437))) * 0.5f);
}
let _e442 = (*n_1);
let _e443 = (_e442 - 0.5f);
let _e444 = (_e443 * 3.1415927f);
let _e445 = (*s);
let _e447 = ((_e444 * _e445) - 0.7853982f);
let _e448 = (_e443 * -3.1415927f);
let _e449 = (*s);
let _e451 = exp((_e448 * _e449));
let _e452 = (*n_1);
let _e459 = (*s);
let _e463 = (select(1f, -1f, ((_e452 - (floor((_e452 / 2f)) * 2f)) < 0.5f)) * exp((_e448 * (1f - _e459))));
return (vec2<f32>(((_e451 + (1.4142f * sin(_e447))) + _e463), (_e444 * ((-(_e451) + (1.4142f * cos(_e447))) + _e463))) * 0.5f);
}
fn hrSwing_f(k_3: ptr<function, i32>, y: ptr<function, f32>) -> vec2<f32> {
var m_1: vec2<f32>;
var param_84: f32;
var param_85: f32;
var m2_: vec2<f32>;
var param_86: f32;
var param_87: f32;
var m2_1: vec2<f32>;
var param_88: f32;
var param_89: f32;
var phi_6670_: vec2<f32>;
var phi_1254_: bool;
var phi_1262_: bool;
let _e436 = (*k_3);
let _e439 = hrRod[_e436][2u];
let _e440 = max(_e439, 0.01f);
let _e441 = (*y);
let _e442 = (*k_3);
let _e445 = hrRod[_e442][1u];
let _e448 = clamp(((_e441 - _e445) / _e440), 0f, 1f);
let _e451 = given.uOwn[6i];
if (abs(_e451) < 1f) {
let _e454 = (*k_3);
let _e463 = table_2[(_e454 - (i32(floor((f32(_e454) / f32(5i)))) * 5i))];
param_84 = _e463;
param_85 = _e448;
let _e464 = hrMode_f((&param_84), (&param_85));
phi_6670_ = _e464;
} else {
phi_6670_ = vec2<f32>(0f, 0f);
}
let _e466 = phi_6670_;
m_1 = _e466;
let _e468 = m_1[0u];
m_1 = (_e466 * select(1f, -1f, (_e468 < 0f)));
if (_e451 > 0f) {
let _e473 = (*k_3);
let _e482 = table_2[(_e473 - (i32(floor((f32(_e473) / f32(5i)))) * 5i))];
param_86 = ((2f * _e482) + 2f);
param_87 = _e448;
let _e485 = hrMode_f((&param_86), (&param_87));
m2_ = _e485;
let _e486 = m_1;
let _e488 = m2_[0u];
m_1 = mix(_e486, (_e485 * select(1f, -1f, (_e488 < 0f))), vec2(_e451));
}
if (_e451 < 0f) {
let _e495 = (*k_3);
let _e504 = (*k_3);
let _e512 = (3.1415927f * clamp(((_e448 * (2f - (_e448 * (1f - (0.45f * sin((f32(_e495) * 2.4f))))))) / (1f + (0.45f * sin((f32(_e504) * 2.4f))))), 0f, 1f));
let _e513 = sin(_e512);
let _e514 = m_1;
m_1 = mix(_e514, vec2<f32>((((0.9f * _e513) * _e513) * (1.3f - (0.3f * _e513))), (((5.6548667f * _e513) * cos(_e512)) * 0.9f)), vec2(-(_e451)));
}
let _e528 = (*k_3);
let _e529 = (_e528 == 3i);
phi_1254_ = _e529;
if _e529 {
phi_1254_ = (_e451 == 0f);
}
let _e532 = phi_1254_;
phi_1262_ = _e532;
if _e532 {
let _e534 = given.uKeys;
phi_1262_ = (_e534 > 0.002f);
}
let _e537 = phi_1262_;
if _e537 {
param_88 = 5f;
param_89 = _e448;
let _e538 = hrMode_f((&param_88), (&param_89));
m2_1 = _e538;
let _e539 = m_1;
let _e541 = m2_1[0u];
let _e546 = given.uKeys;
m_1 = mix(_e539, (_e538 * select(1f, -1f, (_e541 < 0f))), vec2((0.85f * _e546)));
}
let _e550 = m_1;
let _e551 = (*k_3);
let _e554 = hrRod[_e551][3u];
return ((_e550 * _e554) * vec2<f32>(1f, (1f / _e440)));
}
fn hrRoom_f(p_4: ptr<function, vec2<f32>>) -> vec3<f32> {
var lv_1: array<f32, 5>;
var fw: vec3<f32>;
var ro: vec3<f32>;
var h_1: vec3<f32>;
var R: vec4<f32>;
var rd: vec3<f32>;
var q_3: vec3<f32>;
var qw: vec3<f32>;
var param_90: vec2<f32>;
var param_91: vec2<f32>;
var L_2: vec3<f32>;
var param_92: vec2<f32>;
var param_93: vec2<f32>;
var param_94: vec2<f32>;
var m_2: vec2<f32>;
var R_1: vec4<f32>;
var sx: vec2<f32>;
var sw: vec2<f32>;
var param_95: i32;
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
var param_106: vec2<f32>;
var lo: vec2<f32>;
var hi: vec2<f32>;
var param_107: vec3<f32>;
var param_108: i32;
var param_109: f32;
var R_2: vec4<f32>;
var R_3: vec4<f32>;
var Lr: vec3<f32>;
var param_110: vec3<f32>;
var h_2: vec3<f32>;
var g: vec2<f32>;
var param_111: f32;
var param_112: f32;
var param_113: f32;
var param_114: f32;
var param_115: f32;
var param_116: f32;
var param_117: f32;
var param_118: f32;
var param_119: f32;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var param_124: f32;
var param_125: vec2<f32>;
var param_126: i32;
var param_127: f32;
var sw_1: vec2<f32>;
var param_128: i32;
var param_129: f32;
var param_130: f32;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var param_134: f32;
var param_135: f32;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var param_139: f32;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var s1_1: vec2<f32>;
var param_144: vec3<f32>;
var param_145: vec3<f32>;
var param_146: vec3<f32>;
var s2_1: vec2<f32>;
var param_147: vec3<f32>;
var param_148: vec3<f32>;
var param_149: vec3<f32>;
var param_150: i32;
var param_151: f32;
var made_1: vec4<f32>;
var param_152: f32;
var param_153: f32;
var param_154: i32;
var param_155: f32;
var param_156: vec4<f32>;
var param_157: f32;
var param_158: f32;
var param_159: f32;
var param_160: f32;
var param_161: f32;
var param_162: vec2<f32>;
var param_163: f32;
var param_164: vec3<f32>;
var param_165: vec3<f32>;
var param_166: vec3<f32>;
var param_167: vec3<f32>;
var param_168: vec3<f32>;
var param_169: vec3<f32>;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: f32;
var param_175: f32;
var param_176: f32;
var param_177: f32;
var param_178: vec3<f32>;
var phi_6799_: f32;
var phi_6671_: i32;
var phi_1570_: bool;
var phi_1580_: bool;
var phi_6672_: i32;
var phi_7047_: f32;
var phi_7052_: f32;
var phi_7049_: f32;
var phi_7050_: f32;
var phi_6726_: vec3<f32>;
var phi_6673_: f32;
var phi_6844_: f32;
var phi_6764_: bool;
var phi_6674_: bool;
var phi_2160_: bool;
var phi_6685_: f32;
var phi_6682_: i32;
var phi_2233_: bool;
var phi_7037_: f32;
var phi_2302_: bool;
var phi_2312_: bool;
var phi_7038_: f32;
var phi_7039_: f32;
var phi_7061_: f32;
var phi_7060_: f32;
var phi_6683_: f32;
var phi_6676_: f32;
var phi_6675_: i32;
var phi_2514_: bool;
var phi_2515_: bool;
var phi_7059_: f32;
var local_4: f32;
var phi_6737_: f32;
var phi_6708_: f32;
var phi_6696_: vec3<f32>;
var phi_6694_: vec3<f32>;
var phi_6705_: f32;
var phi_6755_: vec3<f32>;
var phi_6752_: f32;
var phi_6749_: f32;
var phi_6754_: vec3<f32>;
var phi_6751_: f32;
var phi_6748_: f32;
var phi_6715_: vec3<f32>;
var phi_6713_: f32;
var phi_6778_: vec3<f32>;
var phi_6756_: i32;
var phi_6777_: vec3<f32>;
var phi_6781_: vec3<f32>;
var phi_6780_: vec3<f32>;
var phi_6779_: i32;
var phi_6814_: vec3<f32>;
var phi_6810_: f32;
var phi_6823_: f32;
var phi_6888_: vec3<f32>;
var phi_3351_: bool;
var phi_6877_: f32;
var phi_6874_: f32;
var phi_6861_: f32;
var phi_3387_: bool;
var phi_3394_: bool;
var phi_6889_: vec3<f32>;
var phi_6997_: vec3<f32>;
var phi_3509_: bool;
var phi_3522_: bool;
var phi_6903_: f32;
var phi_6902_: f32;
var phi_3720_: bool;
var phi_6909_: f32;
var phi_6918_: vec3<f32>;
var phi_6916_: f32;
var phi_3922_: bool;
var phi_3929_: bool;
var phi_6968_: vec2<f32>;
var phi_6978_: vec2<f32>;
var phi_6971_: f32;
var phi_7107_: vec3<f32>;
var local_5: vec3<f32>;
var local_6: f32;
var local_7: vec3<f32>;
var local_8: vec3<f32>;
let _e542 = given.uDrone;
let _e544 = given.uPad;
let _e546 = given.uTexture;
let _e548 = given.uPhrase;
let _e550 = given.uHits;
let _e553 = given.uCue;
lv_1 = array<f32, 5>(_e542, _e544, _e546, _e548, clamp(((_e550 * _e550) + (0.4f * _e553)), 0f, 1f));
let _e560 = given.uRes[0u];
let _e564 = given.uRes[1u];
let _e565 = ((0.5f * _e560) / _e564);
let _e567 = clamp((0.8f / _e565), 1f, 1.6f);
let _e570 = clamp(((_e565 * _e567) * 1.25f), 0.55f, 1f);
let _e571 = (*p_4);
let _e575 = hrW;
(*p_4) = ((_e571 * _e567) + vec2<f32>(0f, (((_e567 - 1f) * 0.18f) - (0.2f * _e575))));
let _e580 = (_e567 / _e564);
let _e583 = given.uOwn[4i];
let _e585 = max(-(_e583), 0f);
let _e586 = max(_e583, 0f);
phi_6799_ = _e580;
if (_e585 > 0f) {
let _e588 = (*p_4);
let _e590 = (1f + (1.1f * _e585));
(*p_4) = ((_e588 / vec2(_e590)) + ((vec2<f32>(-0.2f, 0.12f) * _e585) * _e570));
phi_6799_ = (_e580 / _e590);
}
let _e598 = phi_6799_;
let _e599 = hrM;
if (_e599 > 0f) {
let _e601 = hrM;
hrAll = (5i + i32(ceil((_e601 * 4f))));
}
phi_6671_ = 0i;
loop {
let _e607 = phi_6671_;
if (_e607 < 5i) {
let _e609 = f32(_e607);
let _e611 = given.uTime;
let _e621 = table_3[_e607];
let _e623 = lv_1[_e607];
let _e626 = given.uEnergy;
let _e630 = lv_1[_e607];
let _e641 = table_4[_e607];
let _e644 = table_5[_e607];
let _e646 = table_6[_e607];
hrRod[_e607] = vec4<f32>((_e641 * _e570), _e644, _e646, ((_e621 * ((0.04f + (((0.8f * _e623) * (0.65f + (0.5f * _e626))) / (0.45f + (0.55f * _e630)))) + ((1.2f * _e553) * (1f - _e553)))) * (0.93f + (0.07f * sin(((_e611 * (0.31f + (0.07f * _e609))) + (_e609 * 2.1f)))))));
hrDeep[_e607] = 1f;
continue;
} else {
break;
}
continuing {
phi_6671_ = (_e607 + 1i);
}
}
let _e653 = given.uTime;
let _e657 = (-0.2f + (0.03f * sin((_e653 * 0.041f))));
let _e658 = sin(_e657);
let _e659 = cos(_e657);
let _e661 = vec3<f32>(_e658, 0f, -(_e659));
fw = _e661;
let _e662 = vec3<f32>(_e659, 0f, _e658);
let _e666 = ((vec3<f32>(0f, 1.38f, 1f) - (_e661 * 7.5f)) + (_e662 * 0.05f));
ro = _e666;
let _e669 = given.uOwn[0i];
let _e670 = (_e669 != 0f);
phi_1570_ = _e670;
if !(_e670) {
let _e674 = given.uOwn[3i];
phi_1570_ = (_e674 != 0f);
}
let _e677 = phi_1570_;
let _e678 = (_e586 > 0f);
let _e679 = (_e677 || _e678);
phi_1580_ = _e679;
if !(_e679) {
let _e683 = given.uOwn[1i];
phi_1580_ = (_e683 != 0f);
}
let _e686 = phi_1580_;
if _e686 {
let _e687 = hrE;
if (_e687 > 0f) {
let _e690 = lv_1[1i];
let _e691 = lv_1[1i];
let _e693 = lv_1[2i];
let _e695 = hrE;
lv_1[1i] = mix(_e690, max(_e691, _e693), _e695);
let _e698 = lv_1[3i];
let _e699 = lv_1[3i];
let _e701 = lv_1[4i];
let _e703 = hrE;
lv_1[3i] = mix(_e698, max(_e699, _e701), _e703);
}
phi_6672_ = 0i;
loop {
let _e706 = phi_6672_;
let _e707 = hrAll;
if (_e706 < _e707) {
let _e709 = f32(_e706);
h_1 = fract(((vec3<f32>(0.618f, 0.381f, 0.83f) * _e709) + vec3<f32>(0.4f, 0.4f, 0.4f)));
let _e721 = hrRod[(_e706 - (i32(floor((f32(_e706) / f32(5i)))) * 5i))];
R = _e721;
let _e722 = (_e706 > 4i);
phi_7047_ = 1f;
if _e722 {
let _e723 = hrM;
let _e729 = h_1[0u];
R[1u] = (0.3f + (0.7f * _e729));
let _e734 = h_1[1u];
R[2u] = (1.1f + (1.1f * _e734));
let _e739 = h_1[2u];
let _e743 = R[3u];
R[3u] = (_e743 * (0.75f + (0.5f * _e739)));
phi_7047_ = smoothstep(0f, 0.25f, (_e723 - (0.25f * (_e709 - 5f))));
}
let _e746 = phi_7047_;
if _e722 {
let _e747 = (_e706 - 5i);
R[0u] = (select(select(select(vec4<f32>(-1.7f, 1.46f, -0.58f, 2.62f)[0i], vec4<f32>(-1.7f, 1.46f, -0.58f, 2.62f)[1i], (1i == _e747)), vec4<f32>(-1.7f, 1.46f, -0.58f, 2.62f)[2i], (2i == _e747)), vec4<f32>(-1.7f, 1.46f, -0.58f, 2.62f)[3i], (3i == _e747)) * _e570);
}
let _e764 = hrM;
let _e768 = R[3u];
R[3u] = (_e768 * (1f - (0.42f * _e764)));
let _e770 = hrE;
phi_7050_ = _e746;
if (_e770 > 0f) {
phi_7052_ = _e746;
if ((_e706 == 2i) || (_e706 == 4i)) {
let _e775 = hrE;
phi_7052_ = (_e746 * (1f - clamp((_e775 * 1.3f), 0f, 1f)));
}
let _e781 = phi_7052_;
let _e783 = R[0u];
if (_e706 == 0i) {
phi_7049_ = -0.1f;
} else {
phi_7049_ = select(1.75f, -2f, (_e706 == 1i));
}
let _e788 = phi_7049_;
let _e790 = hrE;
R[0u] = mix(_e783, (_e788 * _e570), _e790);
let _e792 = hrE;
let _e796 = R[2u];
R[2u] = (_e796 * (1f + (0.12f * _e792)));
let _e798 = hrE;
let _e801 = R[3u];
R[3u] = (_e801 * (1f + (0.75f * _e798)));
let _e803 = hrE;
let _e807 = R[1u];
R[1u] = (_e807 * (1f - (0.45f * _e803)));
phi_7050_ = _e781;
}
let _e810 = phi_7050_;
let _e812 = R[2u];
R[2u] = (_e812 * _e810);
let _e814 = R[3u];
R[3u] = max((_e814 * _e810), 0.0001f);
let _e817 = hrS;
let _e819 = hrB;
let _e823 = R[3u];
R[3u] = (_e823 + (((0.05f * _e817) + (0.03f * _e819)) * _e810));
let _e825 = hrW;
if (_e825 > 0f) {
let _e827 = hrW;
let _e830 = R[1u];
R[1u] = (_e830 * (1f - _e827));
let _e832 = hrW;
let _e835 = R[2u];
R[2u] = (_e835 * (1f - (0.28f * _e832)));
}
let _e837 = hrH;
if (_e837 > 0f) {
let _e840 = R[1u];
let _e842 = h_1[0u];
let _e845 = R[2u];
let _e848 = hrH;
R[1u] = mix(_e840, ((2.5f + (0.5f * _e842)) - (0.8f * _e845)), _e848);
let _e851 = h_1[1u];
let _e853 = hrH;
let _e856 = R[2u];
R[2u] = (_e856 * (1f - ((0.25f * _e851) * _e853)));
}
hrDeep[_e706] = 1f;
if _e678 {
let _e860 = hrAll;
let _e865 = mix(1f, (0.5f + ((3.6f * _e709) / f32((_e860 - 1i)))), _e586);
let _e867 = ro[2u];
let _e870 = fw[2u];
let _e871 = ((1f - _e867) / _e870);
let _e872 = ro[2u];
let _e874 = fw[2u];
let _e875 = ((_e865 - _e872) / _e874);
let _e877 = ro[0u];
let _e879 = fw[0u];
let _e883 = R[0u];
let _e884 = ro[0u];
let _e886 = fw[0u];
R[0u] = ((_e877 + (_e879 * _e875)) + ((((_e883 - _e884) - (_e886 * _e871)) * _e875) / _e871));
hrDeep[_e706] = _e865;
}
let _e893 = hrM;
if ((_e706 < 5i) || (_e893 > 0f)) {
let _e896 = R;
hrRod[_e706] = _e896;
}
continue;
} else {
break;
}
continuing {
phi_6672_ = (_e706 + 1i);
}
}
}
let _e900 = (*p_4)[1u];
let _e901 = (_e900 + 0.034f);
let _e903 = (*p_4)[0u];
let _e909 = ((_e661 + ((_e662 * _e903) * vec3<f32>(0.44247788f, 0.44247788f, 0.44247788f))) + vec3<f32>(0f, (_e901 * 0.44247788f), 0f));
rd = _e909;
let _e911 = given.uLoop;
let _e912 = (6.2831855f * _e911);
hrLamp = vec3<f32>((-2.9f + (0.55f * sin(_e912))), (2.95f + (0.2f * cos(_e912))), 5.4f);
let _e921 = given.uTone;
let _e925 = given.uLevel;
let _e929 = given.uMic;
let _e932 = (mix(vec3<f32>(1f, 0.8f, 0.6f), vec3<f32>(1f, 0.93f, 0.84f), vec3(_e921)) * ((1f + (0.12f * _e925)) + (0.15f * _e929)));
let _e935 = given.uOwn[2i];
let _e936 = (_e935 != 0f);
phi_6726_ = _e932;
if _e936 {
let _e937 = hrN;
let _e941 = hrP;
phi_6726_ = mix((_e932 * (1f - (0.72f * _e937))), vec3<f32>(1.05f, 1.02f, 0.98f), vec3((0.75f * _e941)));
}
let _e946 = phi_6726_;
let _e948 = given.uSpace;
let _e951 = given.uLow;
let _e953 = (mix(0.03f, 0.09f, _e948) + (0.03f * _e951));
let _e955 = ro[2u];
let _e958 = rd[2u];
let _e959 = (-(_e955) / _e958);
let _e961 = rd[1u];
if (_e961 < 0f) {
let _e964 = ro[1u];
let _e966 = rd[1u];
phi_6673_ = (-(_e964) / _e966);
} else {
phi_6673_ = 100000f;
}
let _e969 = phi_6673_;
let _e970 = (_e959 < _e969);
let _e973 = (_e666 + (_e909 * min(_e959, _e969)));
q_3 = _e973;
qw = _e973;
let _e974 = hrW;
phi_6844_ = 0f;
phi_6764_ = false;
phi_6674_ = _e970;
if ((_e974 > 0f) && !(_e970)) {
let _e979 = q_3[0u];
let _e984 = q_3[2u];
param_90 = vec2<f32>(((_e979 * 1.6f) + (_e653 * 0.11f)), ((_e984 * 7f) - (_e653 * 0.16f)));
let _e989 = noise_f((&param_90));
let _e990 = q_3[0u];
let _e994 = q_3[2u];
param_91 = vec2<f32>(((_e990 * 4f) - (_e653 * 0.13f)), ((_e994 * 17f) + (_e653 * 0.21f)));
let _e999 = noise_f((&param_91));
let _e1002 = ((_e989 + (0.6f * _e999)) - 0.8f);
let _e1003 = q_3[2u];
let _e1005 = rd[2u];
let _e1006 = (-(_e1003) / _e1005);
let _e1007 = q_3[0u];
let _e1009 = rd[0u];
let _e1012 = rd[1u];
q_3 = vec3<f32>((_e1007 + (_e1009 * _e1006)), ((-(_e1012) * _e1006) + (0.12f * _e1002)), 0f);
phi_6844_ = _e1002;
phi_6764_ = true;
phi_6674_ = true;
}
let _e1019 = phi_6844_;
let _e1021 = phi_6764_;
let _e1023 = phi_6674_;
let _e1024 = hrLamp;
let _e1025 = q_3;
let _e1026 = (_e1024 - _e1025);
let _e1027 = length(_e1026);
L_2 = (_e1026 / vec3(_e1027));
param_92 = (_e1025.xy * vec2<f32>(2.1f, 2.9f));
let _e1032 = noise_f((&param_92));
let _e1034 = q_3;
param_93 = ((_e1034.xy * vec2<f32>(7f, 9f)) + vec2<f32>(3f, 3f));
let _e1038 = noise_f((&param_93));
let _e1040 = ((_e1032 * 0.6f) + (_e1038 * 0.4f));
if _e1023 {
let _e1042 = L_2[2u];
let _e1043 = q_3;
param_94 = ((_e1043.xy * vec2<f32>(26f, 60f)) + vec2((_e1040 * 4f)));
let _e1049 = noise_f((&param_94));
let _e1055 = hrLamp;
let _e1057 = q_3;
let _e1060 = hrLamp[2u];
let _e1062 = hrLamp[2u];
m_2 = mix(_e1055.xy, _e1057.xy, vec2(((_e1060 - 1f) / _e1062)));
let _e1066 = hrK;
let _e1067 = (_e1066 < 1f);
phi_2160_ = _e1067;
if _e1067 {
let _e1068 = hrN;
let _e1070 = hrW;
phi_2160_ = ((_e1068 < 1f) || (_e1070 < 1f));
}
let _e1074 = phi_2160_;
phi_6683_ = 0f;
if _e1074 {
phi_6685_ = 0f;
phi_6682_ = 0i;
loop {
let _e1076 = phi_6685_;
let _e1078 = phi_6682_;
local_6 = _e1076;
let _e1079 = hrAll;
if (_e1078 < _e1079) {
let _e1082 = hrRod[_e1078];
R_1 = _e1082;
if (_e583 > 0f) {
let _e1084 = hrLamp;
let _e1086 = q_3;
let _e1088 = hrLamp[2u];
let _e1090 = hrDeep[_e1078];
let _e1092 = hrLamp[2u];
m_2 = mix(_e1084.xy, _e1086.xy, vec2(((_e1088 - _e1090) / _e1092)));
}
let _e1097 = R_1[1u];
let _e1098 = R_1[1u];
let _e1100 = R_1[2u];
let _e1101 = (_e1098 + _e1100);
let _e1103 = m_2[0u];
let _e1105 = R_1[0u];
let _e1106 = (_e1103 - _e1105);
let _e1109 = ((_e953 * 1.5f) + (0.06f * _e951));
let _e1111 = m_2[1u];
let _e1112 = R_1[1u];
let _e1114 = (_e1111 < (_e1112 + _e1109));
phi_2233_ = _e1114;
if _e1114 {
phi_2233_ = (abs(_e1106) < (_e1109 + 0.25f));
}
let _e1120 = phi_2233_;
let _e1121 = hrH;
phi_7037_ = _e1076;
if (_e1120 && (_e1121 < 0.5f)) {
sx = smoothstep(vec2((0.2f - _e1109)), vec2((0.2f + _e1109)), abs((vec2(_e1106) + (vec2<f32>(0.05f, -0.05f) * _e951))));
let _e1134 = sx[0u];
let _e1136 = sx[1u];
let _e1140 = R_1[1u];
let _e1142 = R_1[1u];
let _e1144 = m_2[1u];
let _e1149 = hrW;
let _e1152 = hrH;
phi_7037_ = max(_e1076, (((((1f - (0.5f * (_e1134 + _e1136))) * (1f - smoothstep((_e1140 - _e1109), (_e1142 + _e1109), _e1144))) * 0.8f) * (1f - _e1149)) * (1f - _e1152)));
}
let _e1157 = phi_7037_;
let _e1158 = abs(_e1106);
let _e1160 = R_1[3u];
let _e1163 = (_e1158 > (_e1160 + (1.8f * _e953)));
phi_2302_ = _e1163;
if !(_e1163) {
let _e1165 = m_2[1u];
phi_2302_ = (_e1165 < (_e1097 - 0.1f));
}
let _e1169 = phi_2302_;
phi_2312_ = _e1169;
if !(_e1169) {
let _e1171 = m_2[1u];
phi_2312_ = (_e1171 > (_e1101 + _e953));
}
let _e1175 = phi_2312_;
if _e1175 {
phi_7060_ = _e1157;
continue;
}
param_95 = _e1078;
let _e1176 = m_2[1u];
param_96 = _e1176;
let _e1177 = hrSwing_f((&param_95), (&param_96));
sw = _e1177;
let _e1179 = sw[0u];
let _e1181 = (_e1179 + (_e953 * 0.35f));
let _e1182 = hrS;
phi_7039_ = _e1157;
if (_e1182 < 1f) {
param_97 = _e1106;
param_98 = _e1181;
param_99 = (_e953 * 0.5f);
let _e1185 = hrOver_f((&param_97), (&param_98), (&param_99));
param_100 = _e1106;
param_101 = (_e1181 + (_e953 * 0.4f));
param_102 = _e953;
let _e1189 = hrOver_f((&param_100), (&param_101), (&param_102));
param_103 = _e1106;
param_104 = (_e1181 * 0.6f);
param_105 = _e953;
let _e1193 = hrOver_f((&param_103), (&param_104), (&param_105));
let _e1195 = (((_e1185 * 0.45f) + (_e1189 * 0.275f)) + (_e1193 * 0.12f));
let _e1202 = m_2[1u];
let _e1207 = hrH;
if (_e1207 > 0f) {
let _e1211 = m_2[1u];
phi_7038_ = smoothstep((_e1097 - _e953), (_e1097 + _e953), _e1211);
} else {
phi_7038_ = 1f;
}
let _e1214 = phi_7038_;
let _e1216 = hrN;
let _e1219 = hrB;
phi_7039_ = max(_e1157, ((((((1f - exp((_e1195 * -1.9f))) * (1f - smoothstep((_e1101 - _e953), (_e1101 + _e953), _e1202))) * 0.8f) * _e1214) * (1f - _e1216)) * (1f - (0.5f * _e1219))));
}
let _e1225 = phi_7039_;
let _e1228 = given.uOwn[1i];
phi_7061_ = _e1225;
if (_e1228 != 0f) {
let _e1232 = sw[0u];
let _e1234 = sw[0u];
let _e1241 = m_2[1u];
let _e1246 = m_2[1u];
phi_7061_ = max(_e1225, ((((abs(_e1228) * 0.7f) * (1f - smoothstep((_e1232 - _e953), (_e1234 + _e953), _e1158))) * smoothstep((_e1097 - _e953), (_e1097 + _e953), _e1241)) * (1f - smoothstep((_e1101 - _e953), (_e1101 + _e953), _e1246))));
}
let _e1252 = phi_7061_;
phi_7060_ = _e1252;
continue;
} else {
break;
}
continuing {
let _e1254 = phi_7060_;
phi_6685_ = _e1254;
phi_6682_ = (_e1078 + 1i);
}
}
let _e2436 = local_6;
phi_6683_ = _e2436;
}
let _e1257 = phi_6683_;
let _e1259 = q_3[1u];
phi_6737_ = _e1042;
phi_6708_ = max(_e1257, (0.35f * exp((_e1259 * -9f))));
phi_6696_ = (vec3<f32>(0.52f, 0.465f, 0.405f) * ((0.88f + (0.15f * _e1040)) + (0.06f * _e1049)));
} else {
let _e1266 = L_2[1u];
let _e1268 = q_3;
param_106 = (_e1268.xz * 3f);
let _e1271 = noise_f((&param_106));
let _e1275 = hrLamp;
let _e1277 = q_3;
let _e1279 = (_e1275.xz - _e1277.xz);
let _e1283 = (_e1279 + (step(abs(_e1279), vec2<f32>(0.0001f, 0.0001f)) * 0.0003f));
phi_6676_ = 0f;
phi_6675_ = 0i;
loop {
let _e1285 = phi_6676_;
let _e1287 = phi_6675_;
local_4 = _e1285;
let _e1288 = hrAll;
if (_e1287 < _e1288) {
let _e1290 = hrH;
let _e1291 = (_e1290 >= 0.5f);
phi_2515_ = _e1291;
if !(_e1291) {
let _e1293 = (_e1287 > 4i);
phi_2514_ = _e1293;
if _e1293 {
let _e1296 = hrRod[_e1287][2u];
phi_2514_ = (_e1296 < 0.05f);
}
let _e1299 = phi_2514_;
phi_2515_ = _e1299;
}
let _e1301 = phi_2515_;
if _e1301 {
phi_7059_ = _e1285;
continue;
}
let _e1302 = q_3;
let _e1306 = hrRod[_e1287][0u];
let _e1308 = hrDeep[_e1287];
let _e1310 = (_e1302.xz - vec2<f32>(_e1306, _e1308));
let _e1312 = ((vec2<f32>(-0.204f, -0.204f) - _e1310) / _e1283);
let _e1314 = ((vec2<f32>(0.204f, 0.204f) - _e1310) / _e1283);
lo = min(_e1312, _e1314);
hi = max(_e1312, _e1314);
let _e1318 = lo[0u];
let _e1320 = lo[1u];
let _e1322 = max(max(_e1318, _e1320), 0f);
let _e1324 = hi[0u];
let _e1326 = hi[1u];
let _e1330 = hrRod[_e1287][1u];
let _e1332 = hrLamp[1u];
let _e1340 = hrH;
let _e1347 = length(max((abs(_e1310) - vec2<f32>(0.2f, 0.2f)), vec2<f32>(0f, 0f)));
phi_7059_ = max(max(_e1285, ((smoothstep(-0.006f, (0.016f + (0.02f * _e1322)), (min(min(_e1324, _e1326), (_e1330 / _e1332)) - _e1322)) * 0.85f) * (1f - _e1340))), (0.7f * exp((_e1347 * -12f))));
continue;
} else {
break;
}
continuing {
let _e1354 = phi_7059_;
phi_6676_ = _e1354;
phi_6675_ = (_e1287 + 1i);
}
}
let _e1357 = q_3[2u];
let _e1363 = local_4;
phi_6737_ = (_e1266 * 1.5f);
phi_6708_ = max(_e1363, (0.3f * exp((_e1357 * -5f))));
phi_6696_ = (vec3<f32>(0.3f, 0.275f, 0.25f) * (0.9f + (0.2f * _e1271)));
}
let _e1366 = phi_6737_;
let _e1368 = phi_6708_;
let _e1370 = phi_6696_;
if _e1023 {
let _e1373 = q_3;
phi_6694_ = _e1373;
} else {
let _e1375 = q_3[0u];
phi_6694_ = vec3<f32>(_e1375, -0.2f, 0f);
}
let _e1378 = phi_6694_;
param_107 = _e1378;
let _e1379 = hrSpot_f((&param_107));
let _e1380 = hrD;
let _e1383 = hrK;
phi_6754_ = vec3<f32>(0.07f, 0.085f, 0.11f);
phi_6751_ = _e1368;
phi_6748_ = _e1379;
phi_6715_ = _e1370;
if ((_e936 || (_e1380 > 0f)) || (_e1383 > 0f)) {
let _e1386 = hrN;
let _e1390 = hrP;
let _e1392 = mix((vec3<f32>(0.07f, 0.085f, 0.11f) * (1f - (0.8f * _e1386))), vec3<f32>(0.42f, 0.44f, 0.47f), vec3(_e1390));
let _e1393 = hrN;
let _e1402 = hrP;
let _e1404 = mix((_e1370 * (1f - (0.75f * _e1393))), (vec3(select(0.7f, 0.8f, _e1023)) * (0.95f + (0.05f * _e1040))), vec3(_e1402));
let _e1407 = given.uKind[0i];
let _e1410 = given.uKind[1i];
let _e1412 = q_3[1u];
let _e1419 = mix(_e1407, _e1410, vec3(clamp(((_e1412 * 0.32f) + (0.25f * (_e1040 - 0.5f))), 0f, 1f)));
let _e1424 = hrD;
let _e1425 = hrP;
let _e1433 = hrP;
let _e1434 = mix(_e1379, (0.75f + (0.35f * _e1379)), _e1433);
let _e1435 = hrK;
phi_6755_ = _e1392;
phi_6752_ = _e1368;
phi_6749_ = _e1434;
if (_e1435 > 0f) {
let _e1437 = q_3;
let _e1440 = ((_e1437.xy - vec2<f32>(0.1f, 1.5f)) * vec2<f32>(0.5f, 0.75f));
if _e1023 {
phi_6705_ = (0.12f + (1.5f * exp(-(dot(_e1440, _e1440)))));
} else {
phi_6705_ = 0.25f;
}
let _e1447 = phi_6705_;
let _e1448 = hrK;
let _e1450 = hrK;
let _e1453 = hrK;
phi_6755_ = (_e1392 * (1f - (0.6f * _e1453)));
phi_6752_ = (_e1368 * (1f - _e1450));
phi_6749_ = mix(_e1434, _e1447, _e1448);
}
let _e1458 = phi_6755_;
let _e1460 = phi_6752_;
let _e1462 = phi_6749_;
phi_6754_ = _e1458;
phi_6751_ = _e1460;
phi_6748_ = _e1462;
phi_6715_ = mix(_e1404, (_e1404 * (vec3<f32>(0.1f, 0.1f, 0.1f) + ((_e1419 * _e1419) * 2.2f))), vec3((_e1424 * (0.9f - (0.6f * _e1425)))));
}
let _e1464 = phi_6754_;
let _e1466 = phi_6751_;
let _e1468 = phi_6748_;
let _e1470 = phi_6715_;
let _e1471 = q_3;
let _e1475 = hrRod[4i][0u];
if _e1023 {
let _e1479 = hrRod[4i][1u];
phi_6713_ = (_e1479 + 0.75f);
} else {
phi_6713_ = 0.9f;
}
let _e1482 = phi_6713_;
let _e1484 = (_e1471.xy - vec2<f32>((_e1475 + 0.1f), _e1482));
param_108 = 4i;
param_109 = 0.5f;
let _e1485 = hrSteel_f((&param_108), (&param_109));
let _e1487 = dot(_e1484, _e1484);
let _e1500 = (_e1470 * ((((((_e946 * _e1366) * (36f / (_e1027 * _e1027))) * _e1468) * (1f - _e1466)) + _e1464) + (((_e1485 * _e550) * exp((_e1487 * -2.6f))) * 0.42f)));
let _e1501 = hrN;
phi_6777_ = _e1500;
if (_e1501 > 0f) {
phi_6778_ = _e1500;
phi_6756_ = 0i;
loop {
let _e1504 = phi_6778_;
let _e1506 = phi_6756_;
local_8 = _e1504;
let _e1507 = hrAll;
if (_e1506 < _e1507) {
let _e1510 = hrRod[_e1506];
R_2 = _e1510;
let _e1512 = q_3[0u];
let _e1514 = R_2[0u];
let _e1517 = q_3[1u];
let _e1519 = R_2[1u];
let _e1522 = R_2[2u];
let _e1526 = vec2<f32>((_e1512 - _e1514), (((_e1517 - _e1519) - (0.5f * _e1522)) * 0.55f));
let _e1527 = hrN;
let _e1535 = (_e1506 - (i32(floor((f32(_e1506) / f32(5i)))) * 5i));
let _e1538 = given.uKind[_e1535];
let _e1541 = lv_1[_e1535];
let _e1545 = dot(_e1526, _e1526);
let _e1550 = R_2[2u];
local_7 = (_e1504 + (((((_e1470 * _e1527) * _e1538) * (0.05f + (0.75f * _e1541))) * exp((_e1545 * -3.2f))) * step(0.05f, _e1550)));
continue;
} else {
break;
}
continuing {
let _e2458 = local_7;
phi_6778_ = _e2458;
phi_6756_ = (_e1506 + 1i);
}
}
let _e2462 = local_8;
phi_6777_ = _e2462;
}
let _e1556 = phi_6777_;
phi_6781_ = _e1556;
if _e1021 {
let _e1565 = hrP;
let _e1573 = hrW;
let _e1578 = qw[2u];
phi_6781_ = (mix((vec3<f32>(0.3f, 0.275f, 0.25f) * ((_e946 * 0.25f) + _e1464)), mix(mix(vec3<f32>(0.012f, 0.016f, 0.018f), vec3<f32>(0.2f, 0.23f, 0.24f), vec3(_e1565)), _e1556, vec3((0.5f + (0.45f * pow((1f - clamp(-(normalize(_e909).y), 0f, 1f)), 5f))))), vec3(smoothstep(0f, 0.6f, _e1573))) * (0.8f + (0.2f * smoothstep(0f, 1.2f, _e1578))));
}
let _e1584 = phi_6781_;
phi_6780_ = _e1584;
phi_6779_ = 0i;
loop {
let _e1586 = phi_6780_;
let _e1588 = phi_6779_;
local_5 = _e1586;
let _e1589 = hrAll;
if (_e1588 < _e1589) {
let _e1592 = hrRod[_e1588];
R_3 = _e1592;
let _e1594 = R_3[2u];
if (_e1594 < 0.03f) {
phi_7107_ = _e1586;
continue;
}
let _e1597 = hrDeep[_e1588];
let _e1599 = R_3[0u];
let _e1601 = (vec3<f32>(_e1599, 0f, _e1597) - _e666);
let _e1602 = dot(_e1601, _e661);
let _e1603 = (_e598 * _e1602);
let _e1604 = (_e1603 * 0.44247788f);
let _e1605 = (*p_4)[0u];
let _e1609 = (((_e1605 * _e1602) * 0.44247788f) - dot(_e1601, _e662));
let _e1611 = ro[1u];
let _e1614 = (_e1611 + ((_e901 * _e1602) * 0.44247788f));
let _e1617 = R_3[3u];
let _e1621 = hrF;
if (abs(_e1609) > (max(0.36f, ((_e1617 * 1.2f) + 0.08f)) + (0.4f * _e1621))) {
phi_7107_ = _e1586;
continue;
}
let _e1625 = R_3[0u];
let _e1627 = R_3[1u];
let _e1628 = vec3<f32>(_e1625, _e1627, _e1597);
let _e1629 = hrLamp;
Lr = normalize((_e1629 - _e1628));
let _e1632 = hrLamp;
let _e1634 = hrLamp;
let _e1637 = (30f / dot((_e1632 - _e1628), (_e1634 - _e1628)));
param_110 = (_e1628 + vec3<f32>(0f, 0.2f, 0f));
let _e1639 = hrSpot_f((&param_110));
let _e1641 = (0.45f + (0.55f * _e1639));
let _e1642 = hrW;
let _e1644 = hrH;
let _e1649 = R_3[1u];
phi_6888_ = _e1586;
if ((_e1614 < (_e1649 + 0.2f)) && (((1f - _e1642) * clamp((1f - (2f * _e1644)), 0f, 1f)) > 0.02f)) {
let _e1654 = hrN;
let _e1658 = hrK;
let _e1662 = hrP;
let _e1664 = mix(((vec3<f32>(0.6f, 0.575f, 0.54f) * (1f - (0.8f * _e1654))) * (1f - (0.9f * _e1658))), vec3<f32>(0.8f, 0.8f, 0.8f), vec3(_e1662));
let _e1665 = hrD;
phi_6814_ = _e1664;
if (_e1665 > 0f) {
let _e1669 = given.uKind[0i];
let _e1673 = hrD;
phi_6814_ = mix(_e1664, (_e1664 * (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e1669 * 1.1f))), vec3(_e1673));
}
let _e1677 = phi_6814_;
let _e1678 = R_3[1u];
let _e1679 = ro[1u];
let _e1681 = rd[1u];
let _e1685 = (_e666 + (_e909 * ((_e1678 - _e1679) / min(_e1681, -0.0001f))));
h_2 = _e1685;
let _e1687 = _e1628.xz;
g = (abs((_e1685.xz - _e1687)) - vec2<f32>(0.2f, 0.2f));
let _e1691 = R_3[1u];
let _e1692 = ro[1u];
if (_e1691 < _e1692) {
param_111 = _e1604;
let _e1695 = g[0u];
param_112 = _e1695;
let _e1696 = hrUp_f((&param_111), (&param_112));
let _e1702 = g[1u];
let _e1706 = rd[1u];
phi_6810_ = (((1f - _e1696) * (1f - smoothstep((_e1603 * -0.88495576f), (_e1603 * 1.7699115f), _e1702))) * step(_e1706, 0f));
} else {
phi_6810_ = 0f;
}
let _e1710 = phi_6810_;
let _e1711 = h_2;
let _e1714 = length((_e1711.xz - _e1687));
let _e1719 = ((_e946 * _e1637) * _e1641);
let _e1721 = Lr[1u];
let _e1734 = ro[0u];
let _e1735 = R_3[0u];
let _e1737 = select(1f, -1f, (_e1734 < _e1735));
let _e1738 = R_3[0u];
let _e1741 = ro[0u];
let _e1745 = rd[0u];
if (abs(_e1745) < 0.00001f) {
phi_6823_ = 0.00001f;
} else {
let _e1748 = rd[0u];
phi_6823_ = _e1748;
}
let _e1750 = phi_6823_;
h_2 = (_e666 + ((_e909 * ((_e1738 + (_e1737 * 0.2f)) - _e1741)) / vec3(_e1750)));
let _e1755 = h_2[2u];
param_113 = _e1604;
param_114 = ((abs((_e1755 - _e1597)) - 0.2f) - _e1604);
let _e1760 = hrUp_f((&param_113), (&param_114));
let _e1763 = h_2[1u];
let _e1764 = R_3[1u];
param_115 = _e1604;
param_116 = (_e1763 - _e1764);
let _e1766 = hrUp_f((&param_115), (&param_116));
param_117 = _e1604;
let _e1769 = h_2[1u];
param_118 = _e1769;
let _e1770 = hrUp_f((&param_117), (&param_118));
let _e1772 = h_2[1u];
let _e1775 = (0.55f + (0.45f * smoothstep(0f, 0.6f, _e1772)));
let _e1777 = Lr[0u];
let _e1789 = ro[2u];
let _e1792 = rd[2u];
h_2 = (_e666 + ((_e909 * ((_e1597 + 0.2f) - _e1789)) / vec3(_e1792)));
let _e1797 = h_2[0u];
let _e1798 = R_3[0u];
param_119 = _e1604;
param_120 = (abs((_e1797 - _e1798)) - 0.2f);
let _e1802 = hrUp_f((&param_119), (&param_120));
let _e1804 = h_2[1u];
let _e1805 = R_3[1u];
param_121 = _e1604;
param_122 = (_e1804 - _e1805);
let _e1807 = hrUp_f((&param_121), (&param_122));
param_123 = _e1604;
let _e1810 = h_2[1u];
param_124 = _e1810;
let _e1811 = hrUp_f((&param_123), (&param_124));
let _e1813 = h_2[1u];
let _e1816 = (0.6f + (0.4f * smoothstep(0f, 0.7f, _e1813)));
let _e1817 = h_2;
let _e1820 = R_3[0u];
param_125 = ((_e1817.xy * 9f) + vec2(_e1820));
let _e1823 = noise_f((&param_125));
let _e1828 = Lr[2u];
phi_6888_ = mix(mix(mix(_e1586, (_e1677 * (((_e1719 * ((_e1721 * 1.15f) + 0.15f)) * (1f - (0.45f * exp((_e1714 * -16f))))) + (_e1464 * 1.6f))), vec3(_e1710)), (_e1677 * (((_e1719 * clamp(((_e1737 * _e1777) * 1.1f), 0f, 1f)) * _e1775) + (_e1464 * _e1775))), vec3((((1f - _e1760) * (1f - _e1766)) * _e1770))), ((_e1677 * (0.97f + (0.06f * _e1823))) * ((((_e1719 * _e1828) * _e1816) * 0.92f) + (_e1464 * _e1816))), vec3((((1f - _e1802) * (1f - _e1807)) * _e1811)));
}
let _e1838 = phi_6888_;
let _e1839 = R_3[1u];
let _e1840 = R_3[2u];
let _e1841 = (_e1839 + _e1840);
let _e1842 = R_3[1u];
let _e1843 = hrW;
let _e1844 = (_e1843 > 0f);
phi_3351_ = _e1844;
if _e1844 {
let _e1845 = R_3[1u];
phi_3351_ = (_e1614 < _e1845);
}
let _e1848 = phi_3351_;
phi_6877_ = 1f;
phi_6874_ = _e1609;
phi_6861_ = _e1614;
if _e1848 {
let _e1849 = R_3[1u];
let _e1851 = ((_e1849 - _e1614) * 1.02f);
let _e1853 = smoothstep(0f, 0.5f, _e1851);
let _e1856 = R_3[1u];
let _e1861 = hrW;
phi_6877_ = (0.6f * _e1861);
phi_6874_ = (_e1609 + ((0.05f * _e1019) * _e1853));
phi_6861_ = ((_e1856 + _e1851) + ((0.04f * _e1019) * _e1853));
}
let _e1864 = phi_6877_;
let _e1866 = phi_6874_;
let _e1868 = phi_6861_;
let _e1869 = hrF;
let _e1870 = (_e1869 > 0f);
phi_3387_ = _e1870;
if _e1870 {
phi_3387_ = (_e1868 > (_e1842 - 0.5f));
}
let _e1874 = phi_3387_;
phi_3394_ = _e1874;
if _e1874 {
phi_3394_ = (_e1868 < (_e1841 + 0.5f));
}
let _e1878 = phi_3394_;
phi_6889_ = _e1838;
if _e1878 {
let _e1879 = clamp(_e1868, _e1842, _e1841);
param_126 = _e1588;
param_127 = _e1879;
let _e1880 = hrSwing_f((&param_126), (&param_127));
let _e1887 = length(vec2<f32>(max((abs(_e1866) - _e1880.x), 0f), (_e1868 - _e1879)));
let _e1888 = hrF;
let _e1890 = hrK;
let _e1899 = (_e1588 - (i32(floor((f32(_e1588) / f32(5i)))) * 5i));
let _e1902 = given.uKind[_e1899];
let _e1906 = lv_1[_e1899];
let _e1923 = hrP;
phi_6889_ = (_e1838 + ((((((_e1902 * ((_e1888 * _e1864) * (1f - _e1890))) * _e946) * (0.1f + (0.6f * _e1906))) * clamp((0.1f + (_e1880.x * 18f)), 0f, 1f)) * ((exp((_e1887 * -9f)) * 0.5f) + (exp((_e1887 * -30f)) * 0.4f))) * (1f - (0.6f * _e1923))));
}
let _e1929 = phi_6889_;
let _e1930 = hrH;
phi_6997_ = _e1929;
if (_e1930 > 0f) {
let _e1941 = given.uKind[(_e1588 - (i32(floor((f32(_e1588) / f32(5i)))) * 5i))];
let _e1943 = hrD;
let _e1946 = hrH;
phi_6997_ = mix(_e1929, mix(vec3<f32>(0.03f, 0.03f, 0.03f), (_e1941 * 0.2f), vec3(_e1943)), vec3((((0.8f * _e1946) * step(_e1841, _e1868)) * (1f - smoothstep((_e1603 * 0.17699115f), (_e1603 * 0.7079646f), abs(_e1866))))));
}
let _e1959 = phi_6997_;
let _e1961 = (_e1868 > (_e1841 + 0.12f));
phi_3509_ = _e1961;
if !(_e1961) {
let _e1964 = hrH;
phi_3509_ = (_e1868 < ((_e1842 - 0.03f) - (0.1f * _e1964)));
}
let _e1969 = phi_3509_;
phi_3522_ = _e1969;
if !(_e1969) {
let _e1972 = R_3[3u];
let _e1974 = hrB;
phi_3522_ = (abs(_e1866) > ((_e1972 + 0.05f) + (0.05f * _e1974)));
}
let _e1979 = phi_3522_;
if _e1979 {
phi_7107_ = _e1959;
continue;
}
param_128 = _e1588;
param_129 = _e1868;
let _e1980 = hrSwing_f((&param_128), (&param_129));
sw_1 = _e1980;
let _e1982 = sw_1[0u];
let _e1983 = hrS;
let _e1986 = max(_e1982, (_e1604 + (0.018f * _e1983)));
let _e1988 = max(0.0105f, (_e1603 * 0.42035398f));
let _e1990 = clamp((_e1866 / _e1986), -1f, 1f);
let _e1993 = sqrt((1f - (_e1990 * _e1990)));
let _e2000 = (_e1588 - (i32(floor((f32(_e1588) / f32(5i)))) * 5i));
param_130 = (0.08f + (0.2f * f32(_e2000)));
let _e2004 = band_f((&param_130));
param_131 = _e1866;
param_132 = _e1986;
param_133 = _e1988;
let _e2005 = hrOver_f((&param_131), (&param_132), (&param_133));
let _e2012 = given.uBands[(2i + (2i * _e2000))];
let _e2015 = hrS;
phi_6903_ = 0f;
phi_6902_ = 0f;
if (_e2015 < 1f) {
param_134 = _e1866;
param_135 = max((_e1986 * (0.28f + (0.5f * _e2004))), _e1604);
param_136 = _e1988;
let _e2019 = hrOver_f((&param_134), (&param_135), (&param_136));
param_137 = _e1866;
param_138 = max((_e1986 * (0.62f + (0.25f * _e2012))), _e1604);
param_139 = _e1988;
let _e2022 = hrOver_f((&param_137), (&param_138), (&param_139));
phi_6903_ = _e2022;
phi_6902_ = _e2019;
}
let _e2024 = phi_6903_;
let _e2026 = phi_6902_;
let _e2030 = (_e1986 / _e1988);
let _e2035 = (_e2005 + (((0.3f * _e2026) + (0.28f * _e2024)) * clamp(((_e2030 * 0.2f) - 0.1f), 0f, 1f)));
let _e2036 = ro[1u];
let _e2041 = hrRod[_e1588][3u];
let _e2042 = hrRod[_e1588][3u];
let _e2047 = sqrt(max(((_e2041 * _e2042) - (_e1866 * _e1866)), 0f));
let _e2048 = (_e1868 - _e1841);
let _e2049 = (((_e1841 - _e2036) / _e1602) * _e2047);
let _e2050 = (_e2048 - _e2049);
param_140 = _e1604;
param_141 = _e2050;
let _e2051 = hrUp_f((&param_140), (&param_141));
let _e2053 = (_e2048 + _e2049);
param_142 = _e1604;
param_143 = _e2053;
let _e2054 = hrUp_f((&param_142), (&param_143));
let _e2071 = R_3[1u];
let _e2073 = R_3[1u];
let _e2076 = ((0.5f * ((1f - _e2051) + (1f - _e2054))) * smoothstep((_e2071 - _e1604), (_e2073 + _e1604), _e1868));
let _e2077 = hrS;
let _e2078 = (_e2077 > 0f);
phi_3720_ = _e2078;
if !(_e2078) {
let _e2082 = given.uOwn[6i];
phi_3720_ = (_e2082 < 0f);
}
let _e2085 = phi_3720_;
phi_6909_ = _e2076;
if _e2085 {
let _e2094 = hrS;
let _e2097 = given.uOwn[6i];
phi_6909_ = mix(_e2076, (smoothstep((_e1842 - _e1604), (_e1842 + _e1604), _e1868) * (1f - smoothstep((_e1841 - _e1604), (_e1841 + _e1604), _e1868))), max(_e2094, max(-(_e2097), 0f)));
}
let _e2103 = phi_6909_;
let _e2106 = -(normalize(_e909));
let _e2107 = hrLamp;
let _e2108 = R_3[0u];
let _e2111 = normalize((_e2107 - vec3<f32>(_e2108, _e1868, 1f)));
let _e2113 = sw_1[1u];
let _e2116 = sw_1[1u];
let _e2121 = sw_1[1u];
let _e2124 = sw_1[1u];
param_144 = (((_e662 * (_e2113 * _e1990)) - (_e661 * (_e2116 * _e1993))) + vec3<f32>(0f, 1f, 0f));
param_145 = _e2111;
param_146 = _e2106;
let _e2129 = hrShine_f((&param_144), (&param_145), (&param_146));
s1_1 = _e2129;
param_147 = (((_e662 * (_e2121 * _e1990)) + (_e661 * (_e2124 * _e1993))) + vec3<f32>(0f, 1f, 0f));
param_148 = _e2111;
param_149 = _e2106;
let _e2130 = hrShine_f((&param_147), (&param_148), (&param_149));
s2_1 = _e2130;
let _e2132 = lv_1[_e2000];
param_150 = _e2000;
param_151 = (0.06f + (0.42f * sqrt(_e2132)));
let _e2136 = hrSteel_f((&param_150), (&param_151));
let _e2137 = hrD;
phi_6918_ = _e2136;
if (_e2137 > 0f) {
let _e2141 = given.uKind[_e2000];
let _e2143 = hrD;
phi_6918_ = mix(_e2136, (_e2141 * 1.15f), vec3(_e2143));
}
let _e2147 = phi_6918_;
if (_e1588 == 4i) {
phi_6916_ = (_e550 * 1.3f);
} else {
phi_6916_ = 0f;
}
let _e2151 = phi_6916_;
let _e2153 = (_e2151 + (0.8f * _e553));
let _e2156 = s1_1[0u];
let _e2157 = s1_1[0u];
let _e2160 = s2_1[0u];
let _e2161 = s2_1[0u];
let _e2166 = clamp(-(_e1990), 0f, 1f);
let _e2173 = (_e946 * (_e1637 * _e1641));
let _e2179 = s1_1[1u];
let _e2181 = s2_1[1u];
let _e2188 = ((_e2173 * ((_e2147 * (((0.23f * ((_e2156 * _e2157) + (_e2160 * _e2161))) + ((0.35f * _e2166) * _e2166)) + (0.25f * _e2153))) + ((mix(_e2147, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.6f, 0.6f, 0.6f)) * (1.1f + (1.2f * _e2153))) * (_e2179 + (_e2181 * 0.6f))))) + (_e1464 * _e2147));
made_1 = vec4<f32>(_e2188.x, _e2188.y, _e2188.z, ((((1f - exp((_e2035 * -3.2f))) * 0.97f) * mix(1f, (0.55f + ((0.45f * _e1990) * _e1990)), clamp(((_e2030 * 0.15f) - 0.2f), 0f, 1f))) * _e2103));
let _e2195 = given.uOwn[1i];
let _e2196 = (_e2195 != 0f);
phi_3922_ = _e2196;
if !(_e2196) {
let _e2200 = given.uOwn[7i];
phi_3922_ = (_e2200 != 0f);
}
let _e2203 = phi_3922_;
phi_3929_ = _e2203;
if !(_e2203) {
phi_3929_ = _e936;
}
let _e2206 = phi_3929_;
let _e2207 = hrK;
if (_e2206 || (_e2207 > 0f)) {
let _e2210 = hrF;
if (_e2210 > 0f) {
let _e2212 = made_1;
let _e2215 = lv_1[_e2000];
let _e2221 = hrF;
let _e2223 = mix(_e2212.xyz, (((_e2147 * _e946) * (0.35f + _e2215)) * (0.5f + (0.5f * _e1993))), vec3(_e2221));
made_1[0u] = _e2223.x;
made_1[1u] = _e2223.y;
made_1[2u] = _e2223.z;
let _e2231 = made_1[3u];
param_152 = _e1604;
param_153 = (abs(_e1866) - _e1986);
let _e2241 = hrUp_f((&param_152), (&param_153));
let _e2244 = hrF;
made_1[3u] = mix(_e2231, ((_e2103 * (((0.75f * _e1993) * _e1993) * clamp(((_e1986 * 14f) - 0.15f), 0f, 1f))) * (1f - _e2241)), _e2244);
}
let _e2250 = sw_1[1u];
let _e2254 = hrB;
phi_6978_ = vec2<f32>(2f, 2f);
phi_6971_ = 1f;
if (_e2254 > 0f) {
let _e2256 = R_3[1u];
let _e2258 = ((_e1868 - _e2256) * 8.695652f);
let _e2261 = ((floor(_e2258) + 0.5f) * 0.115f);
let _e2262 = R_3[2u];
let _e2266 = R_3[1u];
param_154 = _e1588;
param_155 = (_e2266 + _e2261);
let _e2268 = hrSwing_f((&param_154), (&param_155));
let _e2270 = (0.035f + _e2268.x);
if (abs(_e2261) < (floor((_e2262 * 8.695652f)) * 0.115f)) {
phi_6968_ = vec2<f32>((_e1866 / _e2270), ((fract(_e2258) - 0.5f) * 2f));
} else {
phi_6968_ = vec2<f32>(9f, 9f);
}
let _e2279 = phi_6968_;
phi_6978_ = _e2279;
phi_6971_ = _e2270;
}
let _e2281 = phi_6978_;
let _e2283 = phi_6971_;
let _e2284 = R_3[1u];
let _e2288 = hrK;
let _e2295 = made_1;
param_156 = _e2295;
param_157 = _e1990;
param_158 = _e1993;
param_159 = (_e1868 - _e2284);
param_160 = _e1986;
param_161 = _e1604;
param_162 = _e2281;
param_163 = (_e1604 / min(_e2283, 0.0575f));
param_164 = normalize((((_e662 * _e1990) - (_e661 * (_e1993 + 0.02f))) - vec3<f32>(0f, _e2250, 0f)));
param_165 = _e2111;
param_166 = _e2106;
let _e2298 = given.uKind[_e2000];
param_167 = _e2298;
param_168 = (_e2173 * (1f - (0.8f * _e2288)));
param_169 = _e1464;
let _e2299 = lv_1[_e2000];
param_170 = _e2299;
param_171 = ((_e653 * 0.12f) + f32(_e1588));
let _e2300 = hrBody_f((&param_156), (&param_157), (&param_158), (&param_159), (&param_160), (&param_161), (&param_162), (&param_163), (&param_164), (&param_165), (&param_166), (&param_167), (&param_168), (&param_169), (&param_170), (&param_171));
made_1 = _e2300;
let _e2301 = hrB;
let _e2304 = made_1[3u];
made_1[3u] = (_e2304 * mix(_e2103, 1f, _e2301));
}
let _e2306 = made_1;
let _e2309 = made_1[3u];
let _e2313 = abs(_e1866);
let _e2315 = R_3[1u];
param_172 = _e1604;
param_173 = ((_e2313 - 0.036f) + (0.2f * max((_e1868 - _e2315), 0f)));
let _e2320 = hrUp_f((&param_172), (&param_173));
let _e2322 = R_3[1u];
param_174 = _e1604;
param_175 = ((_e1868 - _e2322) - 0.055f);
let _e2325 = hrUp_f((&param_174), (&param_175));
let _e2328 = R_3[1u];
param_176 = _e1604;
param_177 = ((_e1868 - _e2328) + 0.012f);
let _e2331 = hrUp_f((&param_176), (&param_177));
let _e2333 = hrW;
let _e2336 = hrS;
let _e2339 = hrF;
let _e2342 = hrH;
let _e2346 = (_e1866 * 27.777779f);
let _e2361 = hrS;
let _e2364 = hrF;
let _e2367 = hrK;
let _e2370 = hrB;
let _e2375 = given.uOwn[6i];
let _e2391 = hrRod[_e1588][3u];
let _e2394 = hrRod[_e1588][3u];
phi_7107_ = mix(mix(mix(_e1959, _e2306.xyz, vec3((_e2309 * _e1864))), (vec3<f32>(0.05f, 0.048f, 0.045f) + (((_e946 * _e1637) * 0.5f) * exp((((-0.35f - _e2346) * (_e2346 + 0.35f)) * 14f)))), vec3(((((1f - _e2320) * (1f - _e2325)) * _e2331) * ((((_e1864 * (1f - _e2333)) * (1f - _e2336)) * (1f - _e2339)) * (1f - _e2342))))), ((((_e2147 * _e946) * _e1637) * _e1641) * 1f), vec3((((((1f - smoothstep(0f, ((_e1988 * 0.4f) + _e1604), min(abs(_e2050), abs(_e2053)))) * (0.28f + (0.25f * _e2166))) * step(_e2313, _e2391)) * clamp(((_e2047 / _e2394) * 3f), 0f, 1f)) * (((((_e1864 * (1f - _e2361)) * (1f - _e2364)) * (1f - _e2367)) * (1f - _e2370)) * (1f - max(-(_e2375), 0f))))));
continue;
} else {
break;
}
continuing {
let _e2403 = phi_7107_;
phi_6780_ = _e2403;
phi_6779_ = (_e1588 + 1i);
}
}
let _e2406 = local_5;
param_178 = (_e2406 * 1.5f);
let _e2408 = screenOf_f((&param_178));
return _e2408;
}
fn hrRead_f() {
let _e425 = given.uOwn[0i];
hrM = max(_e425, 0f);
hrE = max(-(_e425), 0f);
let _e431 = given.uOwn[1i];
hrS = max(_e431, 0f);
hrB = max(-(_e431), 0f);
let _e437 = given.uOwn[2i];
hrP = max(_e437, 0f);
hrN = max(-(_e437), 0f);
let _e443 = given.uOwn[3i];
hrW = max(_e443, 0f);
hrH = max(-(_e443), 0f);
let _e449 = given.uOwn[5i];
hrD = max(_e449, 0f);
hrK = max(-(_e449), 0f);
let _e455 = given.uOwn[7i];
hrC = max(_e455, 0f);
hrF = max(-(_e455), 0f);
return;
}
fn render_f(p_5: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_179: vec2<f32>;
var param_180: vec2<f32>;
var phi_7331_: vec3<f32>;
hrRead_f();
let _e427 = given.uVar;
if (_e427 < 0.5f) {
let _e429 = (*p_5);
param_179 = _e429;
let _e430 = hrRoom_f((&param_179));
phi_7331_ = _e430;
} else {
let _e431 = (*p_5);
param_180 = _e431;
let _e432 = hrWire_f((&param_180));
phi_7331_ = _e432;
}
let _e434 = phi_7331_;
return _e434;
}
fn worldStand_f(p_6: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_181: f32;
var phi_7332_: f32;
let _e427 = given.uStand[0u];
param_181 = _e427;
let _e428 = rot_f((&param_181));
let _e429 = (*p_6);
(*p_6) = (_e428 * _e429);
let _e433 = given.uBend[0u];
if (_e433 > 1.5f) {
let _e435 = (6.2831855f / _e433);
let _e436 = (*p_6);
let _e437 = length(_e436);
if (_e437 > 0.00001f) {
let _e440 = (*p_6)[1u];
let _e442 = (*p_6)[0u];
phi_7332_ = atan2(_e440, _e442);
} else {
phi_7332_ = 0f;
}
let _e445 = phi_7332_;
let _e452 = abs(((_e445 - (floor((_e445 / _e435)) * _e435)) - (3.1415927f / _e433)));
(*p_6) = (vec2<f32>(cos(_e452), sin(_e452)) * _e437);
}
let _e459 = given.uBend[1u];
let _e461 = (*p_6);
let _e462 = (*p_6);
let _e467 = (*p_6);
(*p_6) = (_e467 * max(0.2f, (1f + ((0.55f * _e459) * dot(_e461, _e462)))));
let _e471 = given.uBend[2u];
let _e474 = (*p_6)[1u];
let _e477 = given.uTime;
let _e481 = (*p_6)[1u];
let _e489 = (*p_6)[0u];
let _e494 = (*p_6)[0u];
let _e503 = (*p_6);
(*p_6) = (_e503 + (vec2<f32>((sin(((_e474 * 9f) + (_e477 * 0.53f))) + (0.6f * sin(((_e481 * 21f) - (_e477 * 0.71f))))), (sin(((_e489 * 8f) - (_e477 * 0.47f))) + (0.6f * sin(((_e494 * 19f) + (_e477 * 0.67f)))))) * (0.02f * _e471)));
let _e505 = (*p_6);
let _e508 = given.uStand[3u];
let _e512 = given.uStand;
return ((_e505 / vec2(_e508)) + _e512.yz);
}
fn main_1() {
var param_182: vec2<f32>;
var param_183: vec2<f32>;
var param_184: vec3<f32>;
var param_185: vec2<f32>;
var param_186: vec3<f32>;
var param_187: f32;
var param_188: vec3<f32>;
var param_189: vec2<f32>;
var phi_6657_: vec2<f32>;
var phi_6658_: vec3<f32>;
hrAll = 5i;
let _e432 = gl_FragCoord_1[0u];
let _e435 = given.uRes[1u];
let _e437 = gl_FragCoord_1[1u];
let _e439 = gl_FragCoord_1;
let _e444 = vec4<f32>(_e432, (_e435 - _e437), _e439.z, _e439.w).xy;
let _e446 = given.uRes;
let _e450 = ((_e444 - (_e446 * 0.5f)) / vec2(_e435));
let _e452 = given.uSize;
let _e455 = (_e450 / vec2((0.5f + _e452)));
let _e457 = given.uWorld;
let _e458 = (_e457 > 0.5f);
phi_6657_ = _e455;
if _e458 {
param_182 = _e455;
let _e459 = worldStand_f((&param_182));
phi_6657_ = _e459;
}
let _e461 = phi_6657_;
param_183 = _e461;
let _e462 = render_f((&param_183));
let _e463 = max(_e462, vec3<f32>(0f, 0f, 0f));
phi_6658_ = _e463;
if _e458 {
param_184 = _e463;
param_185 = _e450;
let _e464 = worldColour_f((&param_184), (&param_185));
phi_6658_ = _e464;
}
let _e466 = phi_6658_;
param_186 = _e466;
let _e468 = given.uHue;
param_187 = _e468;
let _e469 = hueShift_f((&param_186), (&param_187));
param_188 = _e469;
let _e470 = grade_f((&param_188));
let _e472 = given.uTime;
param_189 = (_e444 + vec2((fract(_e472) * 91.7f)));
let _e477 = hash21_f((&param_189));
let _e482 = clamp((_e470 + vec3(((_e477 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e482.x, _e482.y, _e482.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
