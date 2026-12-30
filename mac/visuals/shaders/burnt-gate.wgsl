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
var<private> bgClean: f32;
var<private> bgG: vec2<f32>;
var<private> bgHue: vec3<f32>;
var<private> bgK: f32;
var<private> bgHitD: f32;
var<private> bgNew: f32;
var<private> bgFrost: f32;
var<private> bgBare: f32;
var<private> bgEmber: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e427 = (*p);
(*p) = fract((_e427 * vec2<f32>(105.354f, 406.228f)));
let _e430 = (*p);
let _e431 = (*p);
let _e434 = (*p);
(*p) = (_e434 + vec2(dot(_e430, (_e431 + vec2<f32>(47.04f, 47.04f)))));
let _e438 = (*p)[0u];
let _e440 = (*p)[1u];
return fract((_e438 * _e440));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e427 = (*c);
let _e435 = (*c)[2u];
let _e439 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e427.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e439)) * _e435);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e429 = (*c_1);
let _e434 = (*c_1);
let _e440 = (*c_1)[2u];
let _e442 = (*c_1)[1u];
let _e445 = mix(vec4<f32>(_e429.z, _e429.y, -1f, 0.6666667f), vec4<f32>(_e434.y, _e434.z, 0f, -0.33333334f), vec4(step(_e440, _e442)));
q = _e445;
let _e448 = (*c_1)[0u];
let _e453 = (*c_1)[0u];
let _e458 = q[0u];
let _e459 = (*c_1)[0u];
r = mix(vec4<f32>(_e445.x, _e445.y, _e445.w, _e448), vec4<f32>(_e453, _e445.y, _e445.z, _e445.x), vec4(step(_e458, _e459)));
let _e464 = r[0u];
let _e466 = r[3u];
let _e468 = r[1u];
let _e470 = (_e464 - min(_e466, _e468));
let _e472 = r[2u];
let _e473 = r[3u];
let _e474 = r[1u];
let _e481 = r[0u];
let _e484 = r[0u];
return vec3<f32>(abs((_e472 + ((_e473 - _e474) / ((6f * _e470) + 0.000001f)))), (_e470 / (_e481 + 0.000001f)), _e484);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_5508_: bool;
let _e431 = given.uCalm;
let _e432 = (_e431 <= 0f);
phi_5508_ = _e432;
if _e432 {
let _e434 = given.uPull;
phi_5508_ = (_e434 <= 0f);
}
let _e437 = phi_5508_;
if _e437 {
let _e438 = (*c_2);
return _e438;
}
let _e439 = (*c_2);
param = _e439;
let _e440 = gradeToHsv_f((&param));
h = _e440;
let _e442 = given.uArcMid;
let _e444 = given.uArcWide;
let _e446 = h[0u];
let _e454 = h[1u];
let _e457 = h[2u];
param_1 = vec3<f32>(fract((_e442 + (_e444 * sin((6.2831855f * (_e446 - 0.32f)))))), (_e454 * 0.9f), _e457);
let _e459 = gradeToRgb_f((&param_1));
let _e460 = (*c_2);
let _e462 = given.uPull;
(*c_2) = mix(_e460, _e459, vec3(_e462));
let _e465 = (*c_2);
let _e467 = (*c_2);
(*c_2) = mix(_e467, vec3(dot(_e465, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e431));
let _e471 = min(_e431, 0.5f);
let _e472 = (*c_2);
return ((_e472 * (1f - (0.2f * _e471))) + vec3((0.024f * _e471)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e428 = (*turn);
let _e429 = (_e428 * 6.2831855f);
let _e430 = cos(_e429);
let _e431 = (*c_3);
let _e433 = (*c_3);
let _e438 = (*c_3);
return (((_e431 * _e430) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e433) * sin(_e429))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e438)) * (1f - _e430)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e427 = (*c_4);
return dot(_e427, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_5843_: f32;
var phi_5844_: vec3<f32>;
var phi_5845_: f32;
let _e431 = (*c_5);
let _e435 = given.uTouch[0u];
(*c_5) = (min(_e431, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e435)));
let _e439 = (*c_5);
let _e442 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e439, vec3((1f + (select(1.1f, 0.7f, (_e442 < 0f)) * _e442)))), vec3<f32>(0f, 0f, 0f));
let _e450 = (*c_5);
param_2 = _e450;
let _e451 = worldLight_f((&param_2));
let _e454 = given.uTouch[3u];
phi_5843_ = _e451;
if (_e454 > 0f) {
let _e456 = (*c_5);
(*c_5) = max((_e456 + vec3((_e454 * (1f - (2f * min(_e451, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e464 = (*c_5);
param_3 = _e464;
let _e465 = worldLight_f((&param_3));
phi_5843_ = _e465;
}
let _e467 = phi_5843_;
let _e469 = given.uToned;
if (_e469 > 0f) {
let _e471 = clamp(_e467, 0f, 1f);
if (_e471 < 0.5f) {
let _e475 = given.uTones[0i];
let _e478 = given.uTones[1i];
phi_5844_ = mix(_e475, _e478, vec3(smoothstep(0f, 0.5f, _e471)));
} else {
let _e484 = given.uTones[1i];
let _e487 = given.uTones[2i];
phi_5844_ = mix(_e484, _e487, vec3(smoothstep(0.5f, 1f, _e471)));
}
let _e492 = phi_5844_;
let _e493 = (*c_5);
(*c_5) = mix(_e493, _e492, vec3(_e469));
}
let _e496 = (*c_5);
param_4 = _e496;
let _e497 = worldLight_f((&param_4));
let _e499 = (*c_5);
let _e502 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e497), _e499, vec3((1f + (select(1.2f, 1f, (_e502 < 0f)) * _e502)))), vec3<f32>(0f, 0f, 0f));
let _e512 = given.uMist[3u];
if (_e512 > 0f) {
let _e515 = (*p_1)[1u];
let _e517 = clamp((0.5f + _e515), 0f, 1f);
let _e519 = given.uMistFrom;
if (_e519 < 0f) {
phi_5845_ = mix(1f, (1f - _e517), -(_e519));
} else {
phi_5845_ = mix(1f, _e517, _e519);
}
let _e526 = phi_5845_;
let _e527 = (*c_5);
let _e529 = given.uMist;
(*c_5) = mix(_e527, _e529.xyz, vec3(clamp((_e512 * mix(1f, (1.4f * _e526), abs(_e519))), 0f, 1f)));
}
let _e538 = (*c_5);
let _e540 = given.uEdge;
let _e541 = (*p_1);
return (_e538 * (1f - (_e540 * smoothstep(0.3f, 1.05f, length((_e541 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e427 = (*light);
(*light) = max(_e427, vec3<f32>(0f, 0f, 0f));
let _e429 = (*light);
let _e430 = (*light);
let _e434 = (*light);
(*light) = ((_e429 * (vec3<f32>(1f, 1f, 1f) + (_e430 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e434));
let _e437 = (*light);
return pow(_e437, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn bgS_f(a: ptr<function, f32>, b: ptr<function, f32>, x: ptr<function, f32>) -> f32 {
let _e429 = (*x);
let _e430 = (*a);
let _e432 = (*b);
let _e433 = (*a);
(*x) = clamp(((_e429 - _e430) / (_e432 - _e433)), 0f, 1f);
let _e437 = (*x);
let _e438 = (*x);
let _e440 = (*x);
return ((_e437 * _e438) * (3f - (2f * _e440)));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e432 = (*p_2);
let _e433 = floor(_e432);
let _e434 = (*p_2);
let _e435 = fract(_e434);
f = ((_e435 * _e435) * (vec2<f32>(3f, 3f) - (_e435 * 2f)));
param_5 = _e433;
let _e440 = hash21_f((&param_5));
param_6 = (_e433 + vec2<f32>(1f, 0f));
let _e442 = hash21_f((&param_6));
let _e444 = f[0u];
param_7 = (_e433 + vec2<f32>(0f, 1f));
let _e447 = hash21_f((&param_7));
param_8 = (_e433 + vec2<f32>(1f, 1f));
let _e449 = hash21_f((&param_8));
let _e450 = f[0u];
let _e453 = f[1u];
return mix(mix(_e440, _e442, _e444), mix(_e447, _e449, _e450), _e453);
}
fn bgSmoke_f(c_6: ptr<function, vec3<f32>>, p_3: ptr<function, vec2<f32>>, d: ptr<function, f32>) -> vec3<f32> {
var param_9: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: vec2<f32>;
var param_13: vec2<f32>;
var param_14: f32;
var param_15: f32;
var param_16: f32;
var param_17: f32;
var param_18: f32;
var param_19: f32;
let _e442 = given.uOwn[7i];
let _e445 = given.uTime;
let _e447 = (*p_3);
let _e450 = (*p_3)[1u];
let _e459 = ((_e447 * vec2<f32>(2.6f, 1.5f)) + vec2<f32>((0.35f * sin(((_e450 * 4f) - (_e445 * 0.2f)))), (_e445 * -0.080000006f)));
let _e460 = (_e459 * 1.7f);
param_9 = _e460;
let _e461 = noise_f((&param_9));
param_10 = (_e460 + vec2<f32>(30f, 30f));
let _e463 = noise_f((&param_10));
let _e467 = (_e459 + ((vec2<f32>(_e461, _e463) - vec2<f32>(0.5f, 0.5f)) * 0.6f));
param_11 = (_e467 * 1.3f);
let _e469 = noise_f((&param_11));
param_12 = ((_e467 * 3.1f) + vec2<f32>(4f, 4f));
let _e473 = noise_f((&param_12));
param_13 = (_e467 * 7f);
let _e477 = noise_f((&param_13));
let _e480 = (*p_3)[1u];
param_14 = 0.3f;
param_15 = 0.78f;
param_16 = ((((_e469 * 0.55f) + (_e473 * 0.3f)) + (_e477 * 0.15f)) + (0.14f * _e480));
let _e483 = bgS_f((&param_14), (&param_15), (&param_16));
param_17 = 0.2f;
param_18 = 0f;
let _e484 = (*d);
param_19 = _e484;
let _e485 = bgS_f((&param_17), (&param_18), (&param_19));
let _e488 = (_e483 * (0.75f + (0.25f * _e485)));
let _e489 = (*c_6);
let _e492 = given.uKind[1i];
return mix(_e489, ((vec3<f32>(0.22f, 0.22f, 0.22f) + ((_e492 * 0.75f) * _e492)) + vec3((0.1f * _e488))), vec3(((_e442 * -0.8f) * _e488)));
}
fn bgSteps_f(was: ptr<function, vec3<f32>>, u: ptr<function, f32>, shade: ptr<function, f32>) -> vec3<f32> {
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
var param_31: f32;
let _e441 = (*u);
let _e442 = floor(_e441);
let _e443 = (*u);
let _e444 = fract(_e443);
let _e445 = (_e442 + 1f);
let _e453 = given.uKind[i32((_e445 - (floor((_e445 / 5f)) * 5f)))];
let _e454 = (_e442 + 2f);
let _e462 = given.uKind[i32((_e454 - (floor((_e454 / 5f)) * 5f)))];
param_20 = 0.9f;
param_21 = 1f;
param_22 = _e444;
let _e463 = bgS_f((&param_20), (&param_21), (&param_22));
let _e465 = mix(_e453, _e462, vec3(_e463));
let _e466 = (*was);
param_23 = 0f;
param_24 = 0.55f;
param_25 = _e444;
let _e468 = bgS_f((&param_23), (&param_24), (&param_25));
param_26 = 1f;
param_27 = 0.9f;
param_28 = _e444;
let _e470 = bgS_f((&param_26), (&param_27), (&param_28));
let _e477 = (*shade);
param_29 = 0.1f;
param_30 = 0.02f;
param_31 = _e444;
let _e480 = bgS_f((&param_29), (&param_30), (&param_31));
let _e482 = (*shade);
let _e487 = given.uOwn[6i];
let _e488 = (*u);
return mix(_e466, (((((_e465 * _e465) * (0.35f + ((0.65f * _e468) * _e470))) * (1.05f - (0.1f * _e442))) * _e477) + (((_e465 * 0.16f) * _e480) * _e482)), vec3((_e487 * step(_e488, 4f))));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e427 = (*n);
return fract((sin((_e427 * 127.1f)) * 43758.547f));
}
fn hash22_f(p_4: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_32: vec2<f32>;
var param_33: vec2<f32>;
let _e429 = (*p_4);
param_32 = _e429;
let _e430 = hash21_f((&param_32));
let _e431 = (*p_4);
param_33 = ((_e431 + vec2(_e430)) + vec2<f32>(17.3f, 17.3f));
let _e435 = hash21_f((&param_33));
return vec2<f32>(_e430, _e435);
}
fn bgBeyond_f(p_5: ptr<function, vec2<f32>>, was_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_34: vec2<f32>;
var param_35: vec2<f32>;
var h_1: vec2<f32>;
var param_36: vec2<f32>;
var param_37: f32;
var param_38: f32;
var param_39: f32;
var param_40: f32;
var param_41: f32;
var param_42: f32;
var param_43: f32;
var param_44: f32;
var param_45: f32;
let _e443 = given.uOwn[2i];
let _e444 = max(_e443, 0f);
let _e446 = max(-(_e443), 0f);
let _e447 = (*p_5);
let _e450 = given.uTravel;
param_34 = ((_e447 * vec2<f32>(2.2f, 4f)) + vec2<f32>((_e450 * 0.01f), 3f));
let _e454 = noise_f((&param_34));
let _e456 = (*p_5);
param_35 = ((_e456 * vec2<f32>(5f, 11f)) + vec2<f32>(7f, 7f));
let _e459 = noise_f((&param_35));
let _e461 = ((_e454 * 0.6f) + (_e459 * 0.4f));
let _e464 = given.uKind[0i];
let _e468 = given.uKind[1i];
let _e472 = given.uKind[2i];
let _e476 = given.uKind[3i];
let _e480 = given.uKind[4i];
if (_e444 > 0f) {
let _e483 = (*p_5);
let _e484 = (_e483 * 30f);
param_36 = (floor(_e484) + vec2<f32>(5f, 5f));
let _e487 = hash22_f((&param_36));
h_1 = _e487;
let _e493 = h_1[0u];
let _e495 = fract((_e493 * 41f));
param_37 = 0.5f;
param_38 = 0.8f;
param_39 = _e461;
let _e502 = bgS_f((&param_37), (&param_38), (&param_39));
param_40 = 0.11f;
param_41 = 0f;
param_42 = length(((fract(_e484) - vec2<f32>(0.15f, 0.15f)) - (_e487 * 0.7f)));
let _e508 = bgS_f((&param_40), (&param_41), (&param_42));
let _e516 = given.uHigh;
let _e521 = (*was_1);
(*was_1) = mix(_e521, (((vec3<f32>(0.004f, 0.004f, 0.004f) + ((_e464 * _e464) * (0.05f + ((0.32f * _e461) * _e461)))) + (((_e468 * _e468) * 0.04f) * _e502)) + ((((((((vec3<f32>(0.5f, 0.5f, 0.5f) + ((_e472 * _e472) * 0.5f)) * _e508) * _e495) * _e495) * _e495) * _e495) * 1.6f) * (0.8f + (0.3f * _e516)))), vec3(_e444));
}
if (_e446 > 0f) {
let _e525 = (*was_1);
let _e527 = (*p_5)[1u];
let _e537 = given.uLevel;
param_43 = 0.45f;
param_44 = 0.8f;
param_45 = _e461;
let _e541 = bgS_f((&param_43), (&param_44), (&param_45));
(*was_1) = mix(_e525, ((mix((_e476 * _e476), (_e480 * _e480), vec3(clamp(((0.5f + (_e527 * 1.1f)) + (0.3f * (_e461 - 0.5f))), 0f, 1f))) * (0.8f + (0.2f * _e537))) + vec3((0.3f * _e541))), vec3(_e446));
}
let _e547 = (*was_1);
return _e547;
}
fn band_f(x_1: ptr<function, f32>) -> f32 {
let _e427 = (*x_1);
let _e429 = (clamp(_e427, 0f, 1f) * 15f);
let _e431 = i32(floor(_e429));
let _e434 = given.uBands[_e431];
let _e439 = given.uBands[min((_e431 + 1i), 15i)];
return mix(_e434, _e439, fract(_e429));
}
fn bgCracks_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var param_46: vec2<f32>;
var param_47: vec2<f32>;
var far: vec2<f32>;
var param_48: vec2<f32>;
var param_49: f32;
var param_50: f32;
var param_51: f32;
var phi_5700_: i32;
var phi_5701_: vec2<f32>;
let _e434 = (*p_6);
let _e436 = (*p_6);
param_46 = (_e436 * 6f);
let _e438 = noise_f((&param_46));
let _e439 = (*p_6);
param_47 = ((_e439 * 6f) + vec2<f32>(20f, 20f));
let _e442 = noise_f((&param_47));
let _e445 = ((_e434 * 9f) + (vec2<f32>(_e438, _e442) * 0.5f));
far = vec2<f32>(9f, 9f);
phi_5700_ = 0i;
loop {
let _e448 = phi_5700_;
if (_e448 < 9i) {
let _e461 = (floor(_e445) + vec2<f32>(f32((_e448 - (i32(floor((f32(_e448) / f32(3i)))) * 3i))), f32((_e448 / 3i))));
param_48 = (_e461 + vec2<f32>(40f, 40f));
let _e465 = hash22_f((&param_48));
let _e466 = ((_e445 - (_e461 - vec2<f32>(1f, 1f))) - _e465);
let _e467 = dot(_e466, _e466);
let _e469 = far[0u];
if (_e467 < _e469) {
let _e471 = far[0u];
phi_5701_ = vec2<f32>(_e467, _e471);
} else {
let _e473 = far[0u];
let _e475 = far[1u];
phi_5701_ = vec2<f32>(_e473, min(_e475, _e467));
}
let _e479 = phi_5701_;
far = _e479;
continue;
} else {
break;
}
continuing {
phi_5700_ = (_e448 + 1i);
}
}
let _e482 = far[1u];
let _e485 = far[0u];
param_49 = 0.09f;
param_50 = 0.01f;
param_51 = (sqrt(_e482) - sqrt(_e485));
let _e488 = bgS_f((&param_49), (&param_50), (&param_51));
return _e488;
}
fn bgFoam_f(q_1: ptr<function, vec2<f32>>, swell: ptr<function, f32>) -> vec3<f32> {
var h_2: vec2<f32>;
var param_52: vec2<f32>;
var phi_5704_: vec3<f32>;
var phi_5703_: i32;
var phi_5708_: f32;
var phi_5707_: f32;
var phi_5705_: i32;
var phi_5710_: vec3<f32>;
var phi_5713_: f32;
var phi_5711_: vec3<f32>;
var local: vec3<f32>;
var local_1: vec3<f32>;
var local_2: f32;
var local_3: f32;
var local_4: vec3<f32>;
let _e430 = (*q_1);
phi_5704_ = vec3<f32>(0f, 0f, 0f);
phi_5703_ = -1i;
phi_5708_ = 9f;
loop {
let _e433 = phi_5704_;
let _e435 = phi_5703_;
let _e437 = phi_5708_;
local = _e433;
if (_e435 <= 1i) {
phi_5707_ = _e437;
phi_5705_ = -1i;
phi_5710_ = _e433;
loop {
let _e440 = phi_5707_;
let _e442 = phi_5705_;
let _e444 = phi_5710_;
local_1 = _e444;
local_2 = _e440;
if (_e442 <= 1i) {
let _e449 = (floor(_e430) + vec2<f32>(f32(_e442), f32(_e435)));
param_52 = (_e449 + vec2<f32>(11.3f, 11.3f));
let _e451 = hash22_f((&param_52));
h_2 = _e451;
let _e452 = (*q_1);
let _e459 = given.uTime;
let _e462 = h_2[1u];
let _e468 = h_2[0u];
let _e474 = ((((_e452 - _e449) - vec2<f32>(0.5f, 0.5f)) - ((_e451 - vec2<f32>(0.5f, 0.5f)) * 0.8f)) - (vec2<f32>(sin(((_e459 * 0.31f) + (_e462 * 30f))), cos(((_e459 * 0.27f) + (_e468 * 30f)))) * 0.06f));
let _e475 = h_2[0u];
let _e477 = h_2[1u];
let _e480 = (*swell);
let _e481 = h_2[0u];
let _e485 = h_2[1u];
let _e492 = ((0.16f + ((0.34f * _e475) * _e477)) + (_e480 * (0.16f + (0.1f * sin(((_e459 * (0.4f + (0.4f * _e481))) + (_e485 * 20f)))))));
let _e494 = (length(_e474) - _e492);
phi_5713_ = _e440;
phi_5711_ = _e444;
if (_e494 < _e440) {
let _e497 = (_e474 / vec2(_e492));
let _e498 = h_2[1u];
phi_5713_ = _e494;
phi_5711_ = vec3<f32>(_e497.x, _e497.y, _e498);
}
let _e503 = phi_5713_;
let _e505 = phi_5711_;
local_3 = _e503;
local_4 = _e505;
continue;
} else {
break;
}
continuing {
let _e519 = local_3;
phi_5707_ = _e519;
phi_5705_ = (_e442 + 1i);
let _e523 = local_4;
phi_5710_ = _e523;
}
}
continue;
} else {
break;
}
continuing {
let _e512 = local_1;
phi_5704_ = _e512;
phi_5703_ = (_e435 + 1i);
let _e516 = local_2;
phi_5708_ = _e516;
}
}
let _e509 = local;
return _e509;
}
fn bgRidge_f(n_1: ptr<function, f32>, g: ptr<function, vec2<f32>>, soft: ptr<function, f32>) -> vec3<f32> {
let _e429 = (*n_1);
(*n_1) = ((2f * _e429) - 1f);
let _e432 = (*n_1);
let _e433 = (*n_1);
let _e435 = (*soft);
let _e437 = sqrt(((_e432 * _e433) + _e435));
let _e439 = (*n_1);
let _e442 = (*g);
let _e443 = (_e442 * ((-2f * _e439) / _e437));
return vec3<f32>((1f - _e437), _e443.x, _e443.y);
}
fn bgN_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var u_1: vec2<f32>;
var param_53: vec2<f32>;
var param_54: vec2<f32>;
var param_55: vec2<f32>;
var param_56: vec2<f32>;
let _e432 = (*p_7);
let _e433 = floor(_e432);
let _e434 = (*p_7);
let _e435 = fract(_e434);
let _e439 = ((_e435 * _e435) * (vec2<f32>(3f, 3f) - (_e435 * 2f)));
u_1 = _e439;
param_53 = _e433;
let _e443 = hash21_f((&param_53));
param_54 = (_e433 + vec2<f32>(1f, 0f));
let _e445 = hash21_f((&param_54));
let _e446 = (_e445 - _e443);
param_55 = (_e433 + vec2<f32>(0f, 1f));
let _e448 = hash21_f((&param_55));
let _e449 = (_e448 - _e443);
param_56 = (_e433 + vec2<f32>(1f, 1f));
let _e451 = hash21_f((&param_56));
let _e454 = (((_e451 - _e443) - _e446) - _e449);
let _e456 = u_1[0u];
let _e460 = u_1[1u];
let _e463 = u_1[0u];
let _e465 = u_1[1u];
let _e472 = (((_e435 * 6f) * (vec2<f32>(1f, 1f) - _e435)) * (vec2<f32>(_e446, _e449) + (_e439.yx * _e454)));
return vec3<f32>((((_e443 + (_e446 * _e456)) + (_e449 * _e460)) + ((_e454 * _e463) * _e465)), _e472.x, _e472.y);
}
fn rot_f(a_1: ptr<function, f32>) -> mat2x2<f32> {
let _e427 = (*a_1);
let _e428 = cos(_e427);
let _e429 = (*a_1);
let _e430 = sin(_e429);
return mat2x2<f32>(vec2<f32>(_e428, -(_e430)), vec2<f32>(_e430, _e428));
}
fn bgFold_f(q_2: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var bend: vec3<f32>;
var param_62: vec2<f32>;
var kink: vec3<f32>;
var param_63: vec2<f32>;
var w: vec2<f32>;
var a_2: vec3<f32>;
var param_64: vec2<f32>;
var b_1: vec3<f32>;
var param_65: vec2<f32>;
var param_66: f32;
var param_67: vec2<f32>;
var param_68: f32;
var k: vec2<f32>;
var c_7: vec3<f32>;
var param_69: vec2<f32>;
var e: vec3<f32>;
var param_70: vec2<f32>;
var param_71: f32;
var param_72: vec2<f32>;
var param_73: f32;
var eg: vec2<f32>;
var param_74: f32;
var param_75: vec2<f32>;
var param_76: f32;
param_57 = 0.6f;
let _e456 = rot_f((&param_57));
param_58 = 1.9f;
let _e457 = rot_f((&param_58));
param_59 = 0.35f;
let _e458 = rot_f((&param_59));
param_60 = -0.7f;
let _e459 = rot_f((&param_60));
param_61 = 1.1f;
let _e460 = rot_f((&param_61));
let _e461 = (*q_2);
param_62 = (((_e456 * _e461) * 2.3f) + vec2<f32>(3f, 3f));
let _e465 = bgN_f((&param_62));
bend = _e465;
let _e466 = (*q_2);
param_63 = ((_e457 * _e466) * 6f);
let _e469 = bgN_f((&param_63));
kink = _e469;
let _e470 = bend;
let _e473 = ((_e470.yz * _e456) * 2.3f);
bend[1u] = _e473.x;
bend[2u] = _e473.y;
let _e480 = ((_e469.yz * _e457) * 6f);
kink[1u] = _e480.x;
kink[2u] = _e480.y;
let _e485 = (*q_2);
let _e488 = bend[0u];
let _e491 = kink[0u];
w = ((_e458 * _e485) + vec2<f32>(((0.3f * _e488) + (0.05f * _e491)), 0f));
let _e496 = bend;
let _e499 = kink;
let _e504 = ((vec2<f32>(1f, 0f) * _e458) + ((_e496.yz * 0.3f) + (_e499.yz * 0.05f)));
let _e505 = (vec2<f32>(0f, 1f) * _e458);
let _e507 = w[0u];
let _e510 = w[1u];
let _e512 = bend[0u];
param_64 = vec2<f32>((_e507 * 4.2f), ((_e510 * 1.1f) + (2f * _e512)));
let _e516 = bgN_f((&param_64));
a_2 = _e516;
let _e517 = w[0u];
let _e520 = w[1u];
let _e522 = bend[0u];
param_65 = vec2<f32>(((_e517 * 8.5f) + 4f), ((_e520 * 1.9f) + _e522));
let _e525 = bgN_f((&param_65));
b_1 = _e525;
let _e527 = a_2[1u];
let _e531 = a_2[2u];
let _e533 = bend;
let _e534 = _e533.yz;
let _e538 = ((_e504 * (_e527 * 4.2f)) + (((_e505 * 1.1f) + (_e534 * 2f)) * _e531));
a_2[1u] = _e538.x;
a_2[2u] = _e538.y;
let _e542 = b_1[1u];
let _e546 = b_1[2u];
let _e552 = b_1[0u];
param_66 = _e552;
param_67 = ((_e504 * (_e542 * 8.5f)) + (((_e505 * 1.9f) + _e534) * _e546));
param_68 = 0.004f;
let _e553 = bgRidge_f((&param_66), (&param_67), (&param_68));
b_1 = _e553;
let _e554 = (*q_2);
let _e557 = bend[0u];
let _e561 = kink[0u];
let _e564 = ((((_e459 * _e554) * 9f) + vec2((2.8f * _e557))) + vec2((0.6f * _e561)));
k = _e564;
let _e565 = bend;
let _e568 = kink;
let _e571 = ((_e565.yz * 2.8f) + (_e568.yz * 0.6f));
let _e573 = ((vec2<f32>(9f, 0f) * _e459) + _e571);
let _e575 = ((vec2<f32>(0f, 9f) * _e459) + _e571);
let _e577 = k[0u];
let _e579 = k[1u];
param_69 = vec2<f32>(_e577, (_e579 * 0.5f));
let _e582 = bgN_f((&param_69));
c_7 = _e582;
let _e586 = kink[0u];
param_70 = (((_e460 * _e564.yx) * 1.9f) + vec2((1.7f * _e586)));
let _e590 = bgN_f((&param_70));
e = _e590;
let _e592 = c_7[1u];
let _e595 = c_7[2u];
let _e600 = c_7[0u];
param_71 = _e600;
param_72 = ((_e573 * _e592) + (_e575 * (_e595 * 0.5f)));
param_73 = 0.004f;
let _e601 = bgRidge_f((&param_71), (&param_72), (&param_73));
c_7 = _e601;
let _e602 = e;
eg = ((_e602.yz * _e460) * 1.9f);
let _e607 = eg[0u];
let _e610 = eg[1u];
let _e614 = e[1u];
let _e616 = e[2u];
let _e619 = kink;
let _e624 = e[0u];
param_74 = _e624;
param_75 = (((_e575 * _e607) + (_e573 * _e610)) + (_e619.yz * ((_e614 + _e616) * 1.7f)));
param_76 = 0.01f;
let _e625 = bgRidge_f((&param_74), (&param_75), (&param_76));
e = _e625;
let _e626 = b_1[0u];
let _e627 = b_1[0u];
let _e628 = (_e626 * _e627);
let _e629 = c_7[0u];
let _e630 = c_7[0u];
let _e631 = (_e629 * _e630);
let _e632 = bend[0u];
let _e633 = (0.4f + _e632);
let _e635 = a_2[0u];
let _e637 = b_1[0u];
let _e641 = c_7[0u];
let _e646 = e[0u];
let _e647 = e[0u];
let _e651 = a_2;
let _e655 = b_1;
let _e661 = c_7;
let _e666 = c_7[0u];
let _e668 = bend;
let _e672 = e[0u];
let _e676 = (((((_e651.yz * 0.06f) + (_e655.yz * (0.102f * _e628))) + (_e661.yz * ((0.042f * _e631) * _e633))) + (_e668.yz * ((0.014f * _e631) * _e666))) + (_e625.yz * (0.0068f * _e672)));
return vec3<f32>(((((_e635 * 0.06f) + ((_e628 * _e637) * 0.034f)) + (((_e631 * _e641) * 0.014f) * _e633)) + ((_e646 * _e647) * 0.0034f)), _e676.x, _e676.y);
}
fn bgEase_f(x_2: ptr<function, f32>) -> f32 {
let _e427 = (*x_2);
let _e428 = (*x_2);
let _e430 = (*x_2);
return ((_e427 * _e428) * (3f - (2f * _e430)));
}
fn bgJoin_f(d_1: ptr<function, f32>, v: ptr<function, vec2<f32>>, r_1: ptr<function, f32>, hue: ptr<function, vec3<f32>>, k_1: ptr<function, f32>) {
var param_77: f32;
let _e432 = (*v);
let _e434 = given.uVar;
if (_e434 > 0.5f) {
let _e437 = (*v)[1u];
let _e438 = (*r_1);
let _e446 = (*v)[0u];
(*v)[0u] = (_e446 * (0.95f + (0.6f * smoothstep(-0.9f, 1.5f, (_e437 / (abs(_e438) + 0.05f))))));
let _e448 = (*v)[1u];
(*v)[1u] = ((0.64f * _e448) + 0.02f);
}
let _e451 = bgClean;
if (_e451 > 0f) {
let _e453 = (*v);
let _e454 = bgClean;
(*v) = mix(_e453, _e432, vec2(_e454));
}
let _e459 = given.uOwn[1i];
if (_e459 > 0f) {
let _e461 = (0.3f * _e459);
param_77 = _e461;
let _e462 = rot_f((&param_77));
let _e463 = (*v);
(*v) = ((_e462 * _e463) * vec2<f32>((1f + (1.5f * _e459)), (1f - _e461)));
}
let _e470 = (*v);
let _e471 = length(_e470);
let _e472 = (*r_1);
let _e473 = (_e471 - _e472);
let _e474 = (*d_1);
let _e477 = (*k_1);
let _e480 = clamp((0.5f + ((0.5f * (_e473 - _e474)) / _e477)), 0f, 1f);
let _e481 = (*v);
let _e485 = (*d_1);
let _e487 = (*k_1);
(*d_1) = (mix(_e473, _e485, _e480) - ((_e487 * _e480) * (1f - _e480)));
let _e492 = bgG;
bgG = mix((_e481 / vec2((_e471 + 0.012f))), _e492, vec2(_e480));
let _e495 = (*hue);
let _e496 = bgHue;
bgHue = mix(_e495, _e496, vec3(_e480));
return;
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_339_: bool;
var phi_346_: bool;
var phi_353_: bool;
let _e428 = (*uv)[0u];
let _e429 = (_e428 < 0f);
phi_339_ = _e429;
if !(_e429) {
let _e431 = (*uv)[0u];
phi_339_ = (_e431 > 1f);
}
let _e434 = phi_339_;
phi_346_ = _e434;
if !(_e434) {
let _e437 = (*uv)[1u];
phi_346_ = (_e437 < 0f);
}
let _e440 = phi_346_;
phi_353_ = _e440;
if !(_e440) {
let _e443 = (*uv)[1u];
phi_353_ = (_e443 > 1f);
}
let _e446 = phi_353_;
if _e446 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e447 = (*uv);
let _e448 = textureSample(uMapT, uMapS, _e447);
return _e448;
}
fn bgField_f(p_8: ptr<function, vec2<f32>>, X: ptr<function, f32>) -> f32 {
var h_3: vec2<f32>;
var param_78: vec2<f32>;
var c_8: vec2<f32>;
var uv_1: vec2<f32>;
var m: vec4<f32>;
var param_79: vec2<f32>;
var param_80: f32;
var param_81: vec2<f32>;
var param_82: f32;
var param_83: vec3<f32>;
var param_84: f32;
var param_85: f32;
var param_86: f32;
var param_87: vec2<f32>;
var param_88: f32;
var param_89: vec3<f32>;
var param_90: f32;
var param_91: f32;
var param_92: vec2<f32>;
var param_93: f32;
var param_94: vec3<f32>;
var param_95: f32;
var param_96: vec2<f32>;
var param_97: f32;
var param_98: f32;
var param_99: vec2<f32>;
var param_100: f32;
var param_101: vec3<f32>;
var param_102: f32;
var param_103: f32;
var param_104: vec2<f32>;
var param_105: f32;
var param_106: vec3<f32>;
var param_107: f32;
var at: vec2<f32>;
var param_108: f32;
var param_109: f32;
var param_110: f32;
var param_111: f32;
var param_112: vec2<f32>;
var param_113: f32;
var param_114: vec3<f32>;
var param_115: f32;
var param_116: f32;
var param_117: vec2<f32>;
var param_118: f32;
var param_119: vec3<f32>;
var param_120: f32;
var param_121: f32;
var param_122: f32;
var param_123: f32;
var phi_5683_: f32;
var phi_5680_: i32;
var phi_5696_: f32;
var phi_5694_: i32;
var phi_5699_: f32;
var phi_5681_: f32;
var local_5: f32;
var phi_5686_: f32;
var phi_5684_: f32;
var phi_5689_: f32;
var phi_5690_: f32;
var phi_5687_: i32;
var phi_5688_: f32;
var phi_5691_: f32;
var phi_5692_: f32;
var phi_5693_: f32;
var local_6: f32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
let _e480 = given.uVar;
let _e481 = (_e480 < 0.5f);
let _e484 = bgK;
let _e485 = (vec2<f32>(0.25f, select(0.31f, 0.25f, _e481)) * _e484);
let _e486 = (*p_8);
bgG = vec2<f32>(0f, 1f);
bgHue = vec3<f32>(0.6f, 0.35f, 0.15f);
phi_5683_ = 0.3f;
phi_5680_ = -1i;
loop {
let _e490 = phi_5683_;
let _e492 = phi_5680_;
local_5 = _e490;
local_7 = _e490;
if (_e492 <= 1i) {
phi_5696_ = _e490;
phi_5694_ = -1i;
loop {
let _e495 = phi_5696_;
let _e497 = phi_5694_;
local_6 = _e495;
if (_e497 <= 1i) {
let _e502 = (floor((_e486 / _e485)) + vec2<f32>(f32(_e497), f32(_e492)));
param_78 = (_e502 + vec2<f32>(3.7f, 3.7f));
let _e504 = hash22_f((&param_78));
h_3 = _e504;
let _e509 = (((_e502 + vec2<f32>(0.5f, 0.5f)) + ((_e504 - vec2<f32>(0.5f, 0.5f)) * 0.62f)) * _e485);
c_8 = _e509;
let _e511 = c_8[0u];
let _e513 = (*X);
let _e517 = c_8[1u];
let _e520 = vec2<f32>((0.5f + ((0.5f * _e511) / _e513)), (0.5f - (0.95f * _e517)));
uv_1 = _e520;
let _e521 = (*p_8);
let _e525 = ((_e521 - _e509) * vec2<f32>(1f, select(0.64f, 1f, _e481)));
let _e527 = bgK;
let _e529 = bgK;
if (dot(_e525, _e525) > ((0.17f * _e527) * _e529)) {
phi_5699_ = _e495;
continue;
}
param_79 = _e520;
let _e532 = piece_f((&param_79));
m = _e532;
let _e534 = m[3u];
if (_e534 < 0.004f) {
phi_5699_ = _e495;
continue;
}
let _e537 = uv_1[0u];
let _e539 = given.uLoop;
let _e544 = abs((fract(((_e537 - _e539) + 0.5f)) - 0.5f));
let _e546 = h_3[0u];
let _e549 = h_3[1u];
let _e552 = fract(((_e546 * 7.3f) + (_e549 * 3.1f)));
let _e553 = m[3u];
let _e561 = given.uEnergy;
let _e564 = (_e553 * ((0.62f + (0.4f * exp(((-(_e544) * _e544) * 26f)))) + (0.3f * _e561)));
let _e571 = h_3[0u];
let _e574 = h_3[0u];
let _e580 = (*p_8);
let _e582 = bgK;
let _e585 = given.uTime;
let _e587 = h_3[1u];
let _e594 = m[3u];
let _e597 = bgK;
param_80 = _e495;
param_81 = (_e580 - _e509);
param_82 = ((((-0.22f + (0.16f * smoothstep(0f, 0.2f, _e564))) + ((0.07f + ((0.1f * _e552) * _e552)) * smoothstep((0.05f + (0.25f * _e571)), (0.7f + (0.3f * _e574)), _e564))) * _e582) + (0.003f * sin(((_e585 * 0.23f) + (_e587 * 40f)))));
param_83 = (_e532.xyz / vec3(_e594));
param_84 = (0.05f * _e597);
bgJoin_f((&param_80), (&param_81), (&param_82), (&param_83), (&param_84));
let _e599 = param_80;
phi_5699_ = _e599;
continue;
} else {
break;
}
continuing {
let _e601 = phi_5699_;
phi_5696_ = _e601;
phi_5694_ = (_e497 + 1i);
}
}
continue;
} else {
break;
}
continuing {
let _e790 = local_6;
phi_5683_ = _e790;
phi_5680_ = (_e492 + 1i);
}
}
let _e604 = (*X);
let _e605 = (_e604 * 1.1235955f);
let _e607 = given.uPad;
let _e799 = local_7;
phi_5686_ = _e799;
if (_e607 > 0f) {
param_85 = _e607;
let _e609 = bgEase_f((&param_85));
if _e481 {
phi_5681_ = _e605;
} else {
phi_5681_ = (_e604 * -1.1235955f);
}
let _e612 = phi_5681_;
let _e613 = (*p_8);
let _e619 = bgK;
let _e622 = local_5;
param_86 = _e622;
param_87 = (_e613 - vec2<f32>((-0.4f * _e612), 0.12f));
param_88 = ((-0.22f + (0.37f * _e609)) * _e619);
let _e625 = given.uKind[1i];
param_89 = _e625;
param_90 = 0.07f;
bgJoin_f((&param_86), (&param_87), (&param_88), (&param_89), (&param_90));
let _e626 = param_86;
let _e627 = (*p_8);
let _e633 = bgK;
param_91 = _e626;
param_92 = (_e627 - vec2<f32>((0.47f * _e612), -0.17f));
param_93 = ((-0.22f + (0.31f * _e609)) * _e633);
param_94 = _e625;
param_95 = 0.07f;
bgJoin_f((&param_91), (&param_92), (&param_93), (&param_94), (&param_95));
let _e635 = param_91;
phi_5686_ = _e635;
}
let _e637 = phi_5686_;
let _e639 = given.uPhrase;
phi_5689_ = _e637;
if (_e639 > 0f) {
let _e642 = (*p_8)[1u];
let _e645 = (*p_8)[0u];
let _e651 = (*p_8)[0u];
let _e656 = (*p_8)[0u];
let _e658 = ((_e656 / _e605) + 0.15f);
phi_5684_ = (((_e642 - 0.3f) - (0.045f * sin(((_e645 * 3.4f) + 0.8f)))) - (0.02f * sin((_e651 * 9f))));
if (_e480 > 0.5f) {
let _e660 = (*p_8)[1u];
let _e665 = (*p_8)[0u];
phi_5684_ = (((_e660 - 0.17f) - ((0.55f * _e658) * _e658)) - (0.02f * sin((_e665 * 8f))));
}
let _e671 = phi_5684_;
let _e672 = (*p_8)[0u];
let _e681 = (*p_8)[0u];
param_96 = vec2<f32>((_e681 * 11f), 3f);
let _e684 = noise_f((&param_96));
param_97 = _e639;
let _e687 = bgEase_f((&param_97));
param_98 = _e637;
param_99 = vec2<f32>(max((abs((_e672 - (_e604 * 0.13483146f))) - (_e604 * 0.5168539f)), 0f), (_e671 * 1.3f));
param_100 = (-0.22f + ((0.19f + (0.06f * _e684)) * _e687));
let _e692 = given.uKind[3i];
param_101 = _e692;
param_102 = 0.04f;
bgJoin_f((&param_98), (&param_99), (&param_100), (&param_101), (&param_102));
let _e693 = param_98;
phi_5689_ = _e693;
}
let _e695 = phi_5689_;
let _e697 = given.uKeys;
phi_5688_ = _e695;
if (_e697 > 0f) {
phi_5690_ = _e695;
phi_5687_ = 0i;
loop {
let _e700 = phi_5690_;
let _e702 = phi_5687_;
local_9 = _e700;
if (_e702 < 4i) {
let _e704 = f32(_e702);
let _e705 = (*p_8);
param_103 = _e700;
param_104 = (_e705 - vec2<f32>(((0.62f - (0.37f * _e704)) * _e605), (0.04f + (0.19f * sin(((_e704 * 2.4f) + 0.7f))))));
param_105 = (-0.22f + (0.232f * _e697));
let _e720 = given.uKind[3i];
param_106 = _e720;
param_107 = 0.03f;
bgJoin_f((&param_103), (&param_104), (&param_105), (&param_106), (&param_107));
let _e721 = param_103;
local_8 = _e721;
continue;
} else {
break;
}
continuing {
let _e804 = local_8;
phi_5690_ = _e804;
phi_5687_ = (_e702 + 1i);
}
}
let _e808 = local_9;
phi_5688_ = _e808;
}
let _e724 = phi_5688_;
let _e725 = (*X);
let _e726 = (1.94f * _e725);
let _e727 = (*p_8);
let _e729 = given.uLoop;
at = (_e727 - vec2<f32>(((_e729 - 0.5f) * _e726), 0.04f));
let _e735 = at[0u];
let _e740 = at[0u];
at[0u] = (_e740 - (_e726 * floor(((_e735 / _e726) + 0.5f))));
let _e743 = given.uHits;
let _e744 = (1f - _e743);
let _e745 = at;
bgHitD = length(_e745);
phi_5691_ = _e724;
if (_e743 > 0f) {
param_108 = 1f;
param_109 = 0.6f;
param_110 = _e744;
let _e750 = bgS_f((&param_108), (&param_109), (&param_110));
param_111 = _e724;
let _e753 = at;
param_112 = _e753;
param_113 = (-0.22f + ((0.33f * smoothstep(0f, 0.35f, _e744)) * _e750));
let _e756 = given.uKind[4i];
param_114 = _e756;
param_115 = 0.05f;
bgJoin_f((&param_111), (&param_112), (&param_113), (&param_114), (&param_115));
let _e757 = param_111;
phi_5691_ = _e757;
}
let _e759 = phi_5691_;
let _e761 = given.uCue;
phi_5692_ = _e759;
if (_e761 > 0f) {
param_116 = _e759;
let _e767 = (*p_8);
param_117 = _e767;
param_118 = (-0.22f + ((1.72f * _e761) * (1f - _e761)));
let _e770 = given.uKind[4i];
param_119 = _e770;
param_120 = 0.07f;
bgJoin_f((&param_116), (&param_117), (&param_118), (&param_119), (&param_120));
let _e771 = param_116;
phi_5692_ = _e771;
}
let _e773 = phi_5692_;
let _e776 = given.uOwn[6i];
phi_5693_ = _e773;
if (_e776 < 0f) {
param_121 = 0f;
param_122 = 1f;
param_123 = -(_e776);
let _e779 = bgS_f((&param_121), (&param_122), (&param_123));
let _e784 = bgG;
bgG = (_e784 * (1f - (2f * _e779)));
phi_5693_ = mix(_e773, (0.085f - _e773), _e779);
}
let _e787 = phi_5693_;
return _e787;
}
fn bgSheet_f(p_9: ptr<function, vec2<f32>>, px: ptr<function, f32>, X_1: ptr<function, f32>) -> vec3<f32> {
var param_124: f32;
var n1_: vec2<f32>;
var param_125: vec2<f32>;
var param_126: vec2<f32>;
var n2_: vec2<f32>;
var param_127: vec2<f32>;
var param_128: vec2<f32>;
var param_129: vec2<f32>;
var param_130: f32;
var g_1: vec2<f32>;
var q_3: vec2<f32>;
var param_131: f32;
var param_132: f32;
var param_133: f32;
var fold: vec3<f32>;
var param_134: vec2<f32>;
var param_135: vec2<f32>;
var param_136: f32;
var param_137: f32;
var param_138: f32;
var f_1: vec3<f32>;
var param_139: vec2<f32>;
var param_140: f32;
var param_141: f32;
var param_142: f32;
var param_143: f32;
var param_144: f32;
var param_145: f32;
var param_146: f32;
var param_147: f32;
var param_148: f32;
var param_149: f32;
var param_150: f32;
var param_151: f32;
var param_152: f32;
var n_2: vec3<f32>;
var param_153: f32;
var param_154: f32;
var param_155: vec2<f32>;
var param_156: f32;
var param_157: f32;
var param_158: f32;
var param_159: vec2<f32>;
var param_160: f32;
var param_161: f32;
var param_162: f32;
var param_163: f32;
var param_164: f32;
var param_165: f32;
var param_166: f32;
var param_167: vec2<f32>;
var param_168: f32;
var param_169: f32;
var param_170: f32;
var param_171: f32;
var param_172: f32;
var param_173: f32;
var param_174: vec2<f32>;
var param_175: vec2<f32>;
var param_176: vec2<f32>;
var param_177: vec3<f32>;
var param_178: f32;
var param_179: f32;
var param_180: f32;
var param_181: vec2<f32>;
var c_9: vec2<f32>;
var param_182: f32;
var param_183: f32;
var param_184: f32;
var param_185: f32;
var param_186: f32;
var param_187: vec3<f32>;
var param_188: f32;
var param_189: f32;
var param_190: vec2<f32>;
var param_191: vec2<f32>;
var param_192: vec3<f32>;
var param_193: vec2<f32>;
var param_194: f32;
var param_195: f32;
var param_196: f32;
var param_197: f32;
var param_198: vec3<f32>;
var phi_5789_: vec2<f32>;
var phi_5790_: vec2<f32>;
var phi_5791_: vec2<f32>;
var phi_5795_: vec2<f32>;
var phi_5794_: vec2<f32>;
var phi_5792_: i32;
var phi_5797_: f32;
var phi_5796_: f32;
var local_10: vec2<f32>;
var local_11: vec2<f32>;
var phi_5803_: vec2<f32>;
var phi_5804_: vec3<f32>;
var phi_5805_: vec3<f32>;
var phi_5806_: vec3<f32>;
var phi_5807_: vec3<f32>;
var phi_5808_: vec3<f32>;
var phi_5819_: f32;
var phi_5817_: vec3<f32>;
var phi_5837_: vec3<f32>;
var phi_4659_: bool;
var phi_5829_: f32;
var phi_5831_: vec3<f32>;
var phi_5830_: i32;
var local_12: vec3<f32>;
var phi_5832_: vec3<f32>;
var phi_5838_: vec3<f32>;
var phi_5839_: vec3<f32>;
var local_13: vec2<f32>;
var local_14: vec3<f32>;
var local_15: vec3<f32>;
let _e512 = (*X_1);
let _e515 = given.uTravel;
let _e516 = (_e515 * 0.01f);
param_124 = 0.5f;
let _e517 = rot_f((&param_124));
let _e518 = (*p_9);
let _e519 = (_e517 * _e518);
let _e520 = (_e519 * 5.5f);
param_125 = (_e520 + vec2<f32>(_e516, 1.7f));
let _e523 = noise_f((&param_125));
param_126 = (_e520 + vec2<f32>(8.3f, (_e515 * -0.01f)));
let _e527 = noise_f((&param_126));
let _e529 = (vec2<f32>(_e523, _e527) - vec2<f32>(0.5f, 0.5f));
n1_ = _e529;
let _e530 = (_e519 * 16f);
param_127 = (_e530 + vec2<f32>(3.1f, 3.1f));
let _e532 = noise_f((&param_127));
param_128 = (_e530 + vec2<f32>(17f, _e516));
let _e535 = noise_f((&param_128));
let _e537 = (vec2<f32>(_e532, _e535) - vec2<f32>(0.5f, 0.5f));
n2_ = _e537;
let _e538 = (*p_9);
let _e542 = bgClean;
param_129 = (_e538 + (((_e529 * 0.09f) + (_e537 * 0.018f)) * (1f - _e542)));
let _e546 = (*X_1);
param_130 = _e546;
let _e547 = bgField_f((&param_129), (&param_130));
let _e548 = bgG;
g_1 = _e548;
let _e549 = bgHue;
let _e551 = mix(vec3<f32>(1f, 0.4f, 0.1f), (_e549 * 1.3f), vec3<f32>(0.35f, 0.35f, 0.35f));
let _e552 = (*p_9);
let _e553 = max(_e547, 0f);
param_131 = 0.15f;
param_132 = 0.04f;
param_133 = _e547;
let _e559 = bgS_f((&param_131), (&param_132), (&param_133));
let _e561 = (_e552 + (((_e548 * exp((_e553 * -9f))) * 0.07f) * _e559));
q_3 = _e561;
let _e564 = given.uOwn[5i];
let _e565 = (_e564 > 0f);
phi_5789_ = vec2<f32>(1f, 1f);
if _e565 {
phi_5789_ = vec2<f32>((1f + (0.5f * _e564)), (1f - (0.85f * _e564)));
}
let _e572 = phi_5789_;
param_134 = (_e561 * _e572);
let _e574 = bgFold_f((&param_134));
fold = _e574;
let _e576 = (_e574.yz * _e572);
fold[1u] = _e576.x;
fold[2u] = _e576.y;
let _e581 = fold;
phi_5790_ = _e581.yz;
if _e565 {
let _e585 = fold;
let _e587 = (_e585.yz * (1f + (0.6f * _e564)));
fold[1u] = _e587.x;
fold[2u] = _e587.y;
let _e590 = fold;
let _e594 = q_3[0u];
let _e596 = q_3[0u];
let _e599 = q_3[1u];
param_135 = vec2<f32>((_e596 * 2f), (_e599 * 0.7f));
let _e602 = noise_f((&param_135));
phi_5790_ = (_e590.yz + vec2<f32>(((0.5f * _e564) * sin(((_e594 * 21f) + (_e602 * 12.566371f)))), 0f));
}
let _e611 = phi_5790_;
let _e612 = (_e564 < 0f);
phi_5791_ = _e611;
if _e612 {
phi_5791_ = (_e611 * (1f + (0.85f * _e564)));
}
let _e617 = phi_5791_;
let _e619 = g_1[1u];
let _e621 = g_1[0u];
let _e623 = atan2(_e619, (_e621 + 0.0001f));
let _e626 = n1_[0u];
let _e630 = n2_[1u];
let _e637 = n1_[1u];
let _e643 = g_1[1u];
let _e645 = g_1[0u];
param_136 = 0.125f;
param_137 = 0.06f;
param_138 = _e547;
let _e656 = bgS_f((&param_136), (&param_137), (&param_138));
let _e658 = (_e617 + (((((vec2<f32>(-(_e643), _e645) * ((0.6f * sin((((_e623 * 7f) + (_e626 * 9f)) + (_e630 * 2f)))) + (0.5f * sin(((_e623 * 16f) + (_e637 * 14f)))))) * exp((_e553 * -14f))) * (1f - exp((_e553 * -60f)))) * 1.2f) * _e656));
let _e660 = given.uTexture;
let _e666 = bgBare;
phi_5795_ = _e658;
if ((((_e660 > 0f) && (_e547 > 0f)) && (_e547 < 0.13f)) && (_e666 < 1f)) {
let _e669 = (*p_9);
param_139 = ((_e669 * 27f) + (_e529 * 2.5f));
param_140 = (0.2f + (0.5f * _e660));
let _e675 = bgFoam_f((&param_139), (&param_140));
f_1 = _e675;
let _e676 = bgBare;
let _e678 = _e675.xy;
param_141 = 1.05f;
param_142 = 0.8f;
param_143 = length(_e678);
let _e681 = bgS_f((&param_141), (&param_142), (&param_143));
param_144 = 0.13f;
param_145 = 0.03f;
param_146 = _e547;
let _e685 = bgS_f((&param_144), (&param_145), (&param_146));
let _e688 = f_1[2u];
phi_5795_ = (_e658 - ((((((_e678 * (1f - _e676)) * _e681) * 1.5f) * _e660) * _e685) * smoothstep(0.1f, 0.5f, _e688)));
}
let _e693 = phi_5795_;
phi_5794_ = _e693;
phi_5792_ = 0i;
loop {
let _e695 = phi_5794_;
let _e697 = phi_5792_;
local_10 = _e695;
local_11 = _e695;
if (_e697 < 3i) {
let _e699 = f32(_e697);
let _e700 = (*p_9);
let _e710 = (_e700 - vec2<f32>(((-0.5f + (0.47f * _e699)) * (_e512 * 1.1235955f)), ((0.1f - (0.26f * _e699)) + ((0.17f * _e699) * _e699))));
let _e713 = given.uTime;
let _e723 = dot(_e710, _e710);
local_13 = (_e695 + (((_e710 * 6f) * (0.3f + (0.5f * sin(((_e713 * (0.13f + (0.04f * _e699))) + (_e699 * 2f)))))) * exp((_e723 * -70f))));
continue;
} else {
break;
}
continuing {
let _e1391 = local_13;
phi_5794_ = _e1391;
phi_5792_ = (_e697 + 1i);
}
}
let _e730 = n1_[1u];
let _e733 = n2_[0u];
let _e738 = g_1[1u];
let _e743 = (0.006f + ((0.03f * clamp(((_e730 + 0.35f) + (0.4f * _e733)), 0f, 1f)) * clamp((0.65f - (0.5f * _e738)), 0f, 1f)));
let _e745 = ((_e547 / _e743) - 1f);
let _e749 = ((_e547 - (_e743 * 2.6f)) / (_e743 * 1.3f));
param_147 = 1.1f;
param_148 = 0.7f;
param_149 = abs(_e745);
let _e751 = bgS_f((&param_147), (&param_148), (&param_149));
param_150 = 1.2f;
param_151 = 0.5f;
param_152 = abs(_e749);
let _e753 = bgS_f((&param_150), (&param_151), (&param_152));
let _e754 = n1_[0u];
let _e755 = n2_[1u];
let _e758 = (_e753 * smoothstep(-0.15f, 0.25f, (_e754 + _e755)));
let _e759 = bgBare;
phi_5797_ = _e758;
phi_5796_ = _e751;
if (_e759 > 0f) {
let _e761 = bgBare;
let _e764 = bgBare;
phi_5797_ = (_e758 * (1f - _e764));
phi_5796_ = (_e751 * (1f - _e761));
}
let _e768 = phi_5797_;
let _e770 = phi_5796_;
let _e772 = local_10;
let _e779 = local_11;
let _e785 = -((mix(_e779, ((_e772 * 0.6f) - ((_e548 * _e745) * 2.6f)), vec2(_e770)) - (((_e548 * _e749) * 1.3f) * _e768)));
let _e789 = normalize(vec3<f32>(_e785.x, _e785.y, 1f));
n_2 = _e789;
let _e790 = normalize(vec3<f32>(-0.62f, 0.64f, 0.62f));
let _e792 = clamp(dot(_e789, _e790), 0f, 1f);
let _e797 = pow(clamp(dot(_e789, normalize((_e790 + vec3<f32>(0f, 0f, 1f)))), 0f, 1f), 70f);
if _e565 {
param_153 = (0.7f - (0.7f * _e564));
let _e803 = rot_f((&param_153));
let _e804 = (*p_9);
phi_5803_ = (_e803 * (_e804 * _e572));
} else {
param_154 = 0.7f;
let _e807 = rot_f((&param_154));
let _e808 = (*p_9);
phi_5803_ = (_e807 * _e808);
}
let _e811 = phi_5803_;
param_155 = ((_e811 * 2.3f) + vec2<f32>(6f, 6f));
let _e814 = noise_f((&param_155));
let _e815 = n1_[0u];
let _e819 = fold[0u];
let _e823 = smoothstep(0.25f, 0.8f, ((_e814 + (0.4f * _e815)) + (2f * (_e819 - 0.05f))));
let _e827 = mix(vec3<f32>(0.36f, 0.365f, 0.37f), vec3<f32>(0.97f, 0.95f, 0.9f), vec3((0.35f + (0.65f * _e823))));
let _e830 = given.uKind[0i];
let _e831 = (_e830 * _e830);
let _e834 = given.uKind[1i];
let _e835 = (_e834 * _e834);
let _e838 = given.uKind[2i];
let _e842 = given.uOwn[3i];
let _e843 = max(_e842, 0f);
let _e845 = max(-(_e842), 0f);
phi_5804_ = _e827;
if (_e843 > 0f) {
let _e848 = (*p_9)[1u];
let _e850 = n1_[0u];
let _e854 = (*p_9)[0u];
param_156 = 0.35f;
param_157 = 0.75f;
param_158 = _e823;
let _e860 = bgS_f((&param_156), (&param_157), (&param_158));
phi_5804_ = mix(_e827, (mix(mix(_e831, _e835, vec3(clamp((((0.5f + _e848) + (0.8f * _e850)) + (0.25f * _e854)), 0f, 1f))), (_e838 * _e838), vec3((0.75f * _e860))) * (0.6f + (0.4f * _e823))), vec3(_e843));
}
let _e870 = phi_5804_;
let _e871 = (_e845 > 0f);
phi_5805_ = _e870;
if _e871 {
phi_5805_ = mix(_e870, (vec3<f32>(0.012f, 0.012f, 0.012f) + (_e831 * 0.05f)), vec3(_e845));
}
let _e877 = phi_5805_;
phi_5806_ = _e877;
if _e612 {
let _e879 = (*p_9);
param_159 = _e879;
let _e880 = bgCracks_f((&param_159));
phi_5806_ = (_e877 * (1f - (0.8f * (-(_e564) * _e880))));
}
let _e886 = phi_5806_;
let _e887 = (*p_9);
let _e896 = (1.15f - (0.55f * length(((_e887 - vec2<f32>((_e512 * -0.56179774f), 0.3f)) * vec2<f32>((0.712f / _e512), 0.9f)))));
param_160 = 0.17f;
param_161 = 0f;
param_162 = _e547;
let _e903 = bgS_f((&param_160), (&param_161), (&param_162));
let _e905 = given.uDrone;
let _e909 = (*p_9)[1u];
let _e911 = n1_[0u];
let _e914 = n2_[0u];
let _e918 = (clamp((_e905 * 1.8f), 0f, 1f) * smoothstep(0f, 0.6f, ((-(_e909) + (0.25f * _e911)) + (0.06f * _e914))));
let _e921 = (*p_9)[0u];
let _e923 = (*X_1);
param_163 = (0.5f + ((0.5f * _e921) / _e923));
let _e926 = band_f((&param_163));
let _e933 = given.uEnergy;
let _e938 = (((_e886 * (0.06f + ((1.25f * _e792) * sqrt(_e792)))) * _e896) + ((_e551 * _e886) * ((((0.12f + (0.4f * _e926)) * _e903) * _e903) + ((0.4f * _e918) * (0.3f + _e933)))));
phi_5807_ = _e938;
if _e871 {
let _e943 = n_2[1u];
let _e946 = n_2[0u];
phi_5807_ = (_e938 + ((((vec3<f32>(0.04f, 0.04f, 0.04f) + (_e835 * 0.4f)) * _e845) * pow(clamp((((_e943 * 0.5f) + (_e946 * -0.7f)) + 0.25f), 0f, 1f), 2f)) * _e896));
}
let _e956 = phi_5807_;
let _e957 = bgBare;
let _e959 = bgFrost;
let _e961 = ((1f - _e957) * (1f - _e959));
let _e962 = n2_[0u];
let _e965 = n1_[0u];
param_164 = 0.075f;
param_165 = 0f;
param_166 = ((_e547 + (0.09f * _e962)) + (0.07f * _e965));
let _e968 = bgS_f((&param_164), (&param_165), (&param_166));
let _e975 = (_e956 * mix(vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.22f, 0.06f), vec3(max(((_e968 * _e961) * 0.85f), (0.7f * _e918)))));
let _e976 = bgFrost;
if (_e976 > 0f) {
let _e980 = (*p_9);
param_167 = (_e980 * 70f);
let _e982 = noise_f((&param_167));
let _e987 = bgFrost;
let _e988 = n2_[0u];
param_168 = 0.07f;
param_169 = 0f;
param_170 = (_e547 + (0.09f * _e988));
let _e991 = bgS_f((&param_168), (&param_169), (&param_170));
phi_5808_ = mix(_e975, (((vec3<f32>(0.5f, 0.56f, 0.6f) * (0.35f + _e792)) * (0.6f + (0.6f * _e982))) * _e896), vec3((_e987 * _e991)));
} else {
phi_5808_ = _e975;
}
let _e996 = phi_5808_;
let _e998 = n2_[1u];
let _e1001 = n1_[1u];
param_171 = 0.028f;
param_172 = 0f;
param_173 = ((_e547 + (0.05f * _e998)) + (0.04f * _e1001));
let _e1004 = bgS_f((&param_171), (&param_172), (&param_173));
let _e1012 = given.uMic;
let _e1019 = given.uTone;
let _e1023 = (0.5f * _e896);
let _e1026 = ((_e996 * (1f - ((0.93f * _e961) * _e1004))) + (((vec3<f32>(1f, 0.97f, 0.92f) * ((_e797 * (0.65f + (0.6f * _e770))) + (pow(clamp(dot(_e789, vec3<f32>(0.5412746f, -0.2952407f, 0.7873085f)), 0f, 1f), 20f) * (0.04f + (0.25f * _e1012))))) * (0.6f + (0.8f * _e1019))) * (0.5f + _e1023)));
let _e1027 = (*p_9);
param_174 = (_e1027 * 3f);
let _e1029 = noise_f((&param_174));
let _e1033 = (*p_9);
param_175 = (_e1033 * 70f);
let _e1035 = noise_f((&param_175));
let _e1039 = (((vec3<f32>(0.07f, 0.072f, 0.077f) * (0.8f + (0.4f * _e1029))) * (0.85f + (0.3f * _e1035))) * _e896);
let _e1041 = given.uSpace;
let _e1047 = n1_[0u];
let _e1050 = smoothstep(-0.085f, -0.045f, ((_e547 + ((0.05f + (0.08f * _e1041)) * dot(_e548, vec2<f32>(-0.62f, 0.64f)))) + (0.02f * _e1047)));
let _e1053 = given.uOwn[2i];
phi_5819_ = _e1050;
phi_5817_ = _e1039;
if (_e1053 != 0f) {
let _e1055 = (*p_9);
param_176 = _e1055;
param_177 = _e1039;
let _e1056 = bgBeyond_f((&param_176), (&param_177));
let _e1058 = abs(_e1053);
phi_5819_ = (_e1050 * (1f - (0.75f * _e1058)));
phi_5817_ = mix(_e1039, (_e1056 * 0.55f), vec3(_e1058));
}
let _e1065 = phi_5819_;
let _e1067 = phi_5817_;
let _e1068 = bgEmber;
phi_5837_ = _e1026;
if (_e1068 > 0f) {
let _e1070 = bgEmber;
phi_5837_ = (_e1026 * (1f - (0.85f * _e1070)));
}
let _e1075 = phi_5837_;
param_178 = 0f;
param_179 = -0.05f;
param_180 = _e547;
let _e1079 = bgS_f((&param_178), (&param_179), (&param_180));
let _e1088 = given.uLevel;
let _e1092 = n1_[0u];
let _e1096 = n1_[1u];
let _e1101 = g_1[1u];
let _e1103 = n2_[0u];
let _e1109 = n2_[1u];
let _e1111 = ((_e547 + (((0.1f * clamp((_e1092 + 0.3f), 0f, 1f)) + (0.12f * clamp((_e1096 + 0.1f), 0f, 1f))) * clamp(((0.15f + _e1101) + (0.5f * _e1103)), 0f, 1f))) + (0.006f * _e1109));
let _e1112 = (*px);
let _e1114 = (*px);
let _e1117 = (smoothstep(-(_e1112), _e1114, _e1111) * step(_e547, 0f));
let _e1118 = bgBare;
let _e1120 = bgEmber;
let _e1122 = ((_e1118 > 0f) || (_e1120 > 0f));
phi_4659_ = _e1122;
if !(_e1122) {
let _e1126 = given.uOwn[6i];
phi_4659_ = (_e1126 > 0f);
}
let _e1129 = phi_4659_;
phi_5829_ = _e1117;
if _e1129 {
let _e1130 = bgBare;
let _e1132 = bgEmber;
let _e1137 = given.uOwn[6i];
phi_5829_ = (_e1117 * (((1f - _e1130) * (1f - _e1132)) * (1f - max(_e1137, 0f))));
}
let _e1143 = phi_5829_;
let _e1154 = (*p_9)[0u];
let _e1156 = (*p_9)[1u];
param_181 = (vec2<f32>((_e1154 * 42f), (_e1156 * 9f)) + (_e529 * 4f));
let _e1161 = noise_f((&param_181));
let _e1170 = abs(_e1111);
phi_5831_ = (mix((((_e1067 * (1f - (0.92f * _e1065))) * (0.6f + (0.4f * _e1079))) + (((_e551 * 0.04f) * exp((_e547 * 30f))) * (0.5f + _e1088))), ((((_e886 * mix(vec3<f32>(0.85f, 0.5f, 0.22f), vec3<f32>(0.8f, 0.75f, 0.7f), vec3(clamp((_e1111 * 18f), 0f, 1f)))) * (0.03f + ((0.5f * _e792) * _e792))) * _e896) * (0.5f + _e1161)), vec3((_e1143 * 0.6f))) + (((vec3<f32>(1f, 0.9f, 0.75f) * _e1143) * _e896) * ((0.7f * _e797) + (0.12f * exp((_e1170 * -500f))))));
phi_5830_ = 0i;
loop {
let _e1179 = phi_5831_;
let _e1181 = phi_5830_;
local_12 = _e1179;
local_15 = _e1179;
if (_e1181 < 2i) {
let _e1183 = f32(_e1181);
let _e1185 = (15f - (5f * _e1183));
param_182 = (0.22f - (0.75f * _e1183));
let _e1188 = rot_f((&param_182));
let _e1189 = (*p_9);
c_9 = (_e1188 * _e1189);
let _e1192 = c_9[0u];
let _e1194 = c_9[1u];
let _e1201 = n2_[0u];
c_9[0u] = (((_e1192 + (0.014f * sin(((_e1194 * 9f) + (_e1183 * 2f))))) + (0.004f * _e1201)) * _e1185);
let _e1205 = c_9[0u];
param_183 = (floor(_e1205) + (31f * _e1183));
let _e1209 = hash11_f((&param_183));
let _e1214 = (0.0005f + (0.005f * exp((min(_e547, 0f) * 90f))));
let _e1215 = c_9[0u];
let _e1222 = (*px);
let _e1225 = (*px);
param_184 = (_e1214 + (0.8f * _e1222));
param_185 = (_e1214 - (0.4f * _e1225));
param_186 = (abs(((fract(_e1215) - 0.3f) - (0.4f * _e1209))) / _e1185);
let _e1228 = bgS_f((&param_184), (&param_185), (&param_186));
let _e1243 = bgBare;
let _e1244 = bgEmber;
let _e1248 = given.uOwn[6i];
local_14 = mix(_e1179, (((_e886 * (0.1f + (0.6f * fract((_e1209 * 9f))))) * _e896) * vec3<f32>(1f, 0.88f, 0.74f)), vec3((((_e1228 * step((0.5f + (0.2f * _e1183)), _e1209)) * (0.3f + (0.6f * _e660))) * (1f - max(max(_e1243, _e1244), max(abs(_e1248), abs(_e1053)))))));
continue;
} else {
break;
}
continuing {
let _e1410 = local_14;
phi_5831_ = _e1410;
phi_5830_ = (_e1181 + 1i);
}
}
let _e1260 = given.uOwn[6i];
let _e1415 = local_15;
phi_5832_ = _e1415;
if (_e1260 > 0f) {
let _e1264 = bgK;
let _e1268 = n1_[1u];
let _e1270 = bgClean;
let _e1275 = local_12;
param_187 = _e1275;
param_188 = ((max(-(_e547), 0f) / (0.026f * sqrt(_e1264))) + ((0.3f * _e1268) * (1f - _e1270)));
param_189 = _e1023;
let _e1276 = bgSteps_f((&param_187), (&param_188), (&param_189));
phi_5832_ = _e1276;
}
let _e1278 = phi_5832_;
let _e1279 = (*px);
let _e1281 = (*px);
let _e1284 = mix(_e1278, _e1075, vec3(smoothstep(-(_e1279), _e1281, _e547)));
let _e1285 = bgEmber;
phi_5838_ = _e1284;
if (_e1285 > 0f) {
let _e1287 = (*p_9)[0u];
let _e1290 = (*p_9)[1u];
let _e1293 = given.uTime;
param_190 = vec2<f32>(((_e1287 * 9f) + 3f), ((_e1290 * 9f) - (_e1293 * 0.07f)));
let _e1297 = noise_f((&param_190));
let _e1298 = (*p_9);
param_191 = ((_e1298 * 23f) + vec2((_e1293 * 0.05f)));
let _e1303 = noise_f((&param_191));
let _e1305 = bgEmber;
let _e1309 = given.uKind[4i];
let _e1314 = abs(_e547);
phi_5838_ = (_e1284 + ((((((_e1309 * _e1309) * vec3<f32>(1.6f, 0.6f, 0.25f)) + vec3<f32>(0.5f, 0.06f, 0f)) * (0.5f * _e1305)) * ((exp((_e1314 * -80f)) * (0.3f + (4f * (_e1297 * _e1303)))) + (0.12f * exp((_e1314 * -14f))))) * (0.7f + (0.6f * _e1088))));
}
let _e1331 = phi_5838_;
let _e1334 = given.uOwn[7i];
phi_5839_ = _e1331;
if (_e1334 < 0f) {
param_192 = (_e1331 * 2.1f);
let _e1337 = (*p_9);
param_193 = _e1337;
param_194 = _e547;
let _e1338 = bgSmoke_f((&param_192), (&param_193), (&param_194));
phi_5839_ = (_e1338 * vec3<f32>(0.4761905f, 0.4761905f, 0.4761905f));
}
let _e1341 = phi_5839_;
let _e1344 = given.uKind[4i];
let _e1348 = given.uHits;
let _e1353 = bgHitD;
let _e1355 = bgHitD;
let _e1360 = abs(_e547);
param_195 = 0.3f;
param_196 = 0.1f;
let _e1365 = bgHitD;
param_197 = _e1365;
let _e1366 = bgS_f((&param_195), (&param_196), (&param_197));
let _e1372 = given.uCue;
let _e1374 = (*p_9);
let _e1375 = (*p_9);
let _e1376 = dot(_e1374, _e1375);
param_198 = (((_e1341 + (((vec3<f32>(1.5f, 0.55f, 0.1f) + (_e1344 * 0.5f)) * _e1348) * (((0.8f + (1.2f * pow(_e1348, 4f))) * exp(((-(_e1353) * _e1355) * 120f))) + ((0.9f * exp((_e1360 * -60f))) * _e1366)))) + (((vec3<f32>(1.1f, 0.42f, 0.1f) * _e1372) * exp((_e1376 * -30f))) * 0.6f)) * 2.1f);
let _e1384 = screenOf_f((&param_198));
return _e1384;
}
fn bgLens_f(v_1: ptr<function, vec2<f32>>, soft_1: ptr<function, f32>) -> vec3<f32> {
var param_199: f32;
var param_200: f32;
var param_201: f32;
var param_202: f32;
var param_203: f32;
var param_204: f32;
var param_205: f32;
var param_206: f32;
var param_207: f32;
var param_208: f32;
var param_209: f32;
var param_210: f32;
let _e440 = (*v_1);
let _e441 = length(_e440);
param_199 = 1.04f;
param_200 = 0.96f;
param_201 = _e441;
let _e442 = bgS_f((&param_199), (&param_200), (&param_201));
let _e443 = (*v_1);
let _e446 = (dot(_e443, vec2<f32>(-0.55f, 0.83f)) / (_e441 + 0.001f));
let _e447 = (*soft_1);
param_202 = 1.16f;
param_203 = 1f;
param_204 = _e441;
let _e450 = bgS_f((&param_202), (&param_203), (&param_204));
param_205 = 0.98f;
param_206 = 0.8f;
param_207 = _e441;
let _e459 = bgS_f((&param_205), (&param_206), (&param_207));
param_208 = 0.1f;
param_209 = -1f;
param_210 = _e446;
let _e461 = bgS_f((&param_208), (&param_209), (&param_210));
let _e465 = (*v_1);
let _e466 = (_e465 - vec2<f32>(-0.32f, 0.45f));
let _e467 = dot(_e466, _e466);
let _e472 = (*soft_1);
return vec3<f32>(((smoothstep(mix(0.55f, 0.8f, _e447), 1f, _e441) * _e450) * (0.75f + (0.3f * _e446))), (_e442 * ((0.3f * (1f - (_e441 * _e441))) + ((smoothstep(0.3f, 0.75f, _e441) * _e459) * _e461))), ((_e442 * exp((_e467 * -60f))) * (1f - _e472)));
}
fn bgFilm_f(p_10: ptr<function, vec2<f32>>, px_1: ptr<function, f32>, X_2: ptr<function, f32>) -> vec3<f32> {
var param_211: f32;
var n1_1: vec2<f32>;
var param_212: vec2<f32>;
var param_213: vec2<f32>;
var n2_1: vec2<f32>;
var param_214: vec2<f32>;
var param_215: vec2<f32>;
var param_216: vec2<f32>;
var param_217: f32;
var b_2: vec2<f32>;
var e_1: vec2<f32>;
var param_218: vec2<f32>;
var param_219: f32;
var param_220: f32;
var param_221: f32;
var param_222: vec2<f32>;
var param_223: vec2<f32>;
var param_224: vec2<f32>;
var param_225: vec2<f32>;
var param_226: vec2<f32>;
var param_227: vec2<f32>;
var param_228: f32;
var param_229: f32;
var param_230: f32;
var param_231: vec2<f32>;
var param_232: f32;
var param_233: f32;
var param_234: f32;
var param_235: f32;
var param_236: f32;
var param_237: f32;
var param_238: vec2<f32>;
var param_239: f32;
var param_240: f32;
var param_241: f32;
var param_242: f32;
var param_243: f32;
var param_244: f32;
var param_245: f32;
var param_246: vec2<f32>;
var f1_: vec3<f32>;
var param_247: vec2<f32>;
var param_248: f32;
var param_249: vec2<f32>;
var param_250: f32;
var param_251: f32;
var param_252: f32;
var param_253: f32;
var l1_: vec3<f32>;
var param_254: vec2<f32>;
var param_255: f32;
var l2_: vec3<f32>;
var param_256: vec2<f32>;
var param_257: f32;
var l: vec3<f32>;
var param_258: vec2<f32>;
var param_259: f32;
var param_260: f32;
var param_261: f32;
var param_262: f32;
var param_263: vec2<f32>;
var param_264: f32;
var param_265: f32;
var param_266: f32;
var param_267: f32;
var param_268: f32;
var param_269: f32;
var param_270: f32;
var param_271: f32;
var param_272: f32;
var param_273: vec2<f32>;
var param_274: vec3<f32>;
var param_275: f32;
var param_276: f32;
var param_277: f32;
var param_278: vec2<f32>;
var param_279: f32;
var param_280: f32;
var param_281: f32;
var param_282: vec3<f32>;
var param_283: f32;
var param_284: f32;
var param_285: f32;
var param_286: f32;
var param_287: f32;
var param_288: f32;
var param_289: f32;
var param_290: f32;
var param_291: vec2<f32>;
var param_292: vec2<f32>;
var param_293: vec3<f32>;
var param_294: vec2<f32>;
var param_295: f32;
var hp: vec2<f32>;
var param_296: f32;
var param_297: f32;
var param_298: f32;
var param_299: f32;
var param_300: f32;
var param_301: f32;
var param_302: f32;
var param_303: f32;
var param_304: f32;
var v_2: vec2<f32>;
var param_305: f32;
var param_306: f32;
var param_307: f32;
var param_308: f32;
var param_309: f32;
var param_310: f32;
var param_311: f32;
var param_312: f32;
var param_313: f32;
var param_314: vec3<f32>;
var phi_5716_: vec2<f32>;
var phi_5714_: f32;
var phi_5728_: f32;
var phi_5717_: f32;
var phi_5718_: vec3<f32>;
var phi_5719_: vec3<f32>;
var phi_5722_: vec3<f32>;
var phi_5721_: vec3<f32>;
var phi_5720_: i32;
var phi_5783_: vec3<f32>;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
var phi_5729_: f32;
var phi_5730_: vec3<f32>;
var phi_5732_: vec3<f32>;
var phi_5738_: vec3<f32>;
var phi_5743_: vec3<f32>;
var phi_5739_: i32;
var phi_5786_: vec3<f32>;
var local_18: vec3<f32>;
var phi_5745_: vec3<f32>;
var phi_5744_: f32;
var phi_5746_: vec3<f32>;
var phi_5747_: vec3<f32>;
var phi_5748_: vec3<f32>;
var phi_5752_: vec3<f32>;
var phi_5754_: f32;
var phi_5749_: f32;
var phi_5760_: vec3<f32>;
var phi_5761_: vec3<f32>;
var phi_5762_: vec3<f32>;
var phi_5779_: vec3<f32>;
var local_19: vec3<f32>;
var local_20: vec3<f32>;
let _e545 = given.uRes[0u];
let _e549 = given.uRes[1u];
let _e551 = (*X_2);
let _e552 = (_e551 * 1.1235955f);
param_211 = 0.5f;
let _e553 = rot_f((&param_211));
let _e554 = (*p_10);
let _e555 = (_e553 * _e554);
let _e557 = given.uTravel;
let _e559 = (_e555 * 5f);
param_212 = (_e559 + vec2<f32>((_e557 * 0.012f), 1.7f));
let _e562 = noise_f((&param_212));
param_213 = (_e559 + vec2<f32>(8.3f, (_e557 * -0.012f)));
let _e566 = noise_f((&param_213));
let _e568 = (vec2<f32>(_e562, _e566) - vec2<f32>(0.5f, 0.5f));
n1_1 = _e568;
let _e569 = (_e555 * 19f);
param_214 = (_e569 + vec2<f32>(3.1f, 3.1f));
let _e571 = noise_f((&param_214));
param_215 = (_e569 + vec2<f32>(17f, (_e557 * 0.036f)));
let _e575 = noise_f((&param_215));
let _e577 = (vec2<f32>(_e571, _e575) - vec2<f32>(0.5f, 0.5f));
n2_1 = _e577;
let _e578 = (*p_10);
let _e582 = bgClean;
param_216 = (_e578 + (((_e568 * 0.1f) + (_e577 * 0.03f)) * (1f - _e582)));
let _e586 = (*X_2);
param_217 = _e586;
let _e587 = bgField_f((&param_216), (&param_217));
let _e588 = (*p_10);
let _e593 = ((abs(_e588) - vec2<f32>((((0.5f * _e545) / _e549) - 0.03f), 0.472f)) + vec2<f32>(0.05f, 0.05f));
b_2 = _e593;
let _e597 = b_2[0u];
let _e599 = b_2[1u];
let _e603 = ((length(max(_e593, vec2<f32>(0f, 0f))) + min(max(_e597, _e599), 0f)) - 0.05f);
let _e606 = given.uOwn[5i];
let _e607 = (_e606 > 0f);
phi_5716_ = vec2<f32>(0f, 0f);
phi_5714_ = _e603;
if _e607 {
let _e608 = (*p_10);
let _e610 = ((_e608 * vec2<f32>(2.173913f, 2.9411764f)) + vec2<f32>(0.5f, 0.5f));
let _e615 = abs(((fract(_e610) - vec2<f32>(0.5f, 0.5f)) * vec2<f32>(0.46f, 0.34f)));
e_1 = (((_e615 + vec2<f32>(-0.185f, -0.125f)) - vec2((0.065f * (1f - _e606)))) - (vec2<f32>(0f, -0.015f) * _e606));
let _e626 = e_1[1u];
e_1[1u] = (_e626 + (0.012f * _e606));
let _e628 = e_1;
let _e632 = e_1[0u];
let _e633 = e_1[1u];
phi_5716_ = floor(_e610);
phi_5714_ = max(_e603, ((length(max(_e628, vec2<f32>(0f, 0f))) + min(max(_e632, _e633), 0f)) - 0.014f));
}
let _e640 = phi_5716_;
let _e642 = phi_5714_;
let _e643 = (_e606 < 0f);
phi_5728_ = _e642;
if _e643 {
phi_5728_ = (_e642 - (_e606 * -0.35f));
}
let _e648 = phi_5728_;
let _e650 = (*p_10)[1u];
let _e653 = (*p_10)[0u];
let _e656 = (*p_10);
param_218 = ((_e656 * 1.6f) + vec2<f32>(4f, 4f));
let _e659 = noise_f((&param_218));
if _e607 {
param_219 = 0.4f;
param_220 = 0.7f;
param_221 = _e606;
let _e663 = bgS_f((&param_219), (&param_220), (&param_221));
param_222 = (_e640 + vec2<f32>(9f, 9f));
let _e666 = hash21_f((&param_222));
phi_5717_ = ((_e663 * 0.5f) * (_e666 - 0.5f));
} else {
phi_5717_ = 0f;
}
let _e670 = phi_5717_;
let _e672 = clamp(((((_e650 + 0.5f) + (0.1f * _e653)) + (0.2f * (_e659 - 0.5f))) + _e670), 0f, 1f);
let _e681 = mix(mix(mix(vec3<f32>(0.55f, 0.07f, 0.005f), vec3<f32>(1.1f, 0.34f, 0.025f), vec3(smoothstep(0f, 0.4f, _e672))), vec3<f32>(0.78f, 0.17f, 0.075f), vec3(smoothstep(0.36f, 0.72f, _e672))), vec3<f32>(0.3f, 0.05f, 0.06f), vec3(smoothstep(0.66f, 1.08f, _e672)));
let _e684 = given.uKind[0i];
let _e685 = (_e684 * _e684);
let _e688 = given.uKind[1i];
let _e689 = (_e688 * _e688);
let _e692 = given.uKind[2i];
let _e693 = (_e692 * _e692);
let _e696 = given.uKind[3i];
let _e700 = given.uOwn[3i];
let _e701 = max(_e700, 0f);
let _e703 = max(-(_e700), 0f);
let _e704 = (_e701 > 0f);
phi_5718_ = _e681;
if _e704 {
phi_5718_ = mix(_e681, (mix(mix(_e685, _e689, vec3(smoothstep(0.05f, 0.5f, _e672))), _e693, vec3(smoothstep(0.5f, 1f, _e672))) * 1.15f), vec3(_e701));
}
let _e715 = phi_5718_;
phi_5719_ = _e715;
if (_e703 > 0f) {
let _e720 = (*p_10);
param_223 = (_e720 * 90f);
let _e722 = noise_f((&param_223));
let _e725 = (*p_10);
param_224 = (_e725 * vec2<f32>(9f, 40f));
let _e727 = noise_f((&param_224));
phi_5719_ = mix(_e715, ((vec3<f32>(0.86f, 0.79f, 0.64f) * (vec3<f32>(0.35f, 0.35f, 0.35f) + (_e688 * 0.65f))) * ((0.9f + (0.12f * _e722)) + (0.16f * _e727))), vec3(_e703));
}
let _e734 = phi_5719_;
let _e735 = (*p_10);
param_225 = ((_e735 * 2.6f) + vec2<f32>(9f, 9f));
let _e738 = noise_f((&param_225));
let _e740 = (*p_10);
param_226 = (_e740 * 1.3f);
let _e742 = noise_f((&param_226));
let _e745 = (_e734 * (0.75f + ((0.6f * _e738) * _e742)));
phi_5722_ = _e745;
if _e643 {
let _e747 = (*p_10);
param_227 = _e747;
let _e748 = bgCracks_f((&param_227));
phi_5722_ = (_e745 * (1f + ((0.85f * _e606) * _e748)));
}
let _e753 = phi_5722_;
phi_5721_ = _e753;
phi_5720_ = 0i;
loop {
let _e755 = phi_5721_;
let _e757 = phi_5720_;
local_16 = _e755;
local_17 = _e755;
if (_e757 < 3i) {
let _e759 = f32(_e757);
let _e760 = (*p_10)[0u];
let _e765 = (*p_10)[1u];
let _e773 = abs(((_e760 - (_e552 * (-0.63f + (0.55f * _e759)))) - (0.004f * sin((2f * (_e765 + _e759))))));
let _e774 = (*px_1);
phi_5783_ = _e755;
if (_e773 < _e774) {
let _e776 = bgNew;
let _e779 = (*px_1);
param_228 = _e779;
param_229 = 0f;
param_230 = _e773;
let _e780 = bgS_f((&param_228), (&param_229), (&param_230));
let _e783 = (*p_10)[1u];
param_231 = vec2<f32>((_e759 * 7f), (_e783 * 5f));
let _e786 = noise_f((&param_231));
phi_5783_ = (_e755 + (((vec3<f32>(0.11f, 0.06f, 0.024f) * (1f - _e776)) * _e780) * smoothstep(0.35f, 0.75f, _e786)));
}
let _e791 = phi_5783_;
local_19 = _e791;
continue;
} else {
break;
}
continuing {
let _e1474 = local_19;
phi_5721_ = _e1474;
phi_5720_ = (_e757 + 1i);
}
}
let _e793 = bgHue;
let _e797 = local_16;
param_232 = 0.2f;
param_233 = 0f;
param_234 = _e587;
let _e799 = bgS_f((&param_232), (&param_233), (&param_234));
let _e803 = local_17;
let _e805 = (*p_10);
let _e806 = (*X_2);
let _e809 = given.uLoop;
let _e815 = ((_e805 - vec2<f32>(((-0.42f * _e806) * cos((6.2831855f * _e809))), 0.03f)) * vec2<f32>(0.8f, 1.15f));
let _e816 = dot(_e815, _e815);
let _e821 = (0.5f + (1.15f * exp((_e816 * -3.4f))));
let _e823 = given.uSpace;
let _e825 = (0.7f + (0.6f * _e823));
let _e827 = vec3(_e701);
let _e829 = bgFrost;
let _e832 = bgBare;
param_235 = (0.18f * _e825);
param_236 = (0.05f * _e825);
param_237 = _e587;
let _e837 = bgS_f((&param_235), (&param_236), (&param_237));
let _e842 = (*p_10);
param_238 = (_e842 * 6f);
let _e844 = noise_f((&param_238));
let _e848 = n2_1[1u];
let _e852 = given.uDrone;
let _e856 = max((((-(_e648) + (0.06f * _e844)) + (0.03f * _e848)) / (0.06f + (0.4f * _e852))), 0f);
param_239 = (0.085f * _e825);
param_240 = 0.015f;
param_241 = _e587;
let _e866 = bgS_f((&param_239), (&param_240), (&param_241));
let _e867 = bgBare;
let _e869 = (_e866 * (1f - _e867));
let _e873 = bgFrost;
let _e880 = (*p_10)[0u];
let _e882 = (*X_2);
param_242 = (0.5f + ((0.5f * _e880) / _e882));
let _e885 = band_f((&param_242));
let _e886 = (_e587 < 0.17f);
if _e886 {
let _e888 = given.uTexture;
param_243 = (0.1f + (0.06f * _e888));
param_244 = 0.01f;
param_245 = _e587;
let _e891 = bgS_f((&param_243), (&param_244), (&param_245));
let _e892 = (*p_10);
param_246 = ((_e892 * 7f) + vec2<f32>(2f, 2f));
let _e895 = noise_f((&param_246));
phi_5729_ = (_e891 * (0.55f + (0.9f * _e895)));
} else {
phi_5729_ = 0f;
}
let _e900 = phi_5729_;
f1_ = vec3<f32>(2f, 0f, 0f);
if _e886 {
let _e901 = (*p_10);
let _e910 = given.uTexture;
param_247 = (((_e901 + (_e568 * 0.03f)) + (_e577 * 0.008f)) * 18f);
param_248 = ((0.1f + (0.7f * _e885)) + (0.5f * _e910));
let _e913 = bgFoam_f((&param_247), (&param_248));
f1_ = _e913;
}
phi_5730_ = vec3<f32>(2f, 0f, 0f);
if (_e587 < 0.08f) {
let _e915 = (*p_10);
param_249 = (((_e915 * 46f) + (_e568 * 3f)) + _e577);
param_250 = (0.4f + (0.5f * _e885));
let _e922 = bgFoam_f((&param_249), (&param_250));
phi_5730_ = _e922;
}
let _e924 = phi_5730_;
let _e926 = f1_[2u];
let _e931 = given.uTexture;
param_251 = (0.055f + (0.02f * _e931));
param_252 = 0.01f;
param_253 = _e587;
let _e934 = bgS_f((&param_251), (&param_252), (&param_253));
let _e935 = bgBare;
let _e938 = bgBare;
let _e941 = f1_[2u];
let _e944 = f1_;
param_254 = _e944.xy;
param_255 = (0.8f - (0.6f * _e941));
let _e946 = bgLens_f((&param_254), (&param_255));
l1_ = (_e946 * (smoothstep(0.15f, 0.5f, (_e900 - (0.35f * _e926))) * (1f - _e938)));
let _e948 = _e924.xy;
param_256 = _e948;
param_257 = 0.3f;
let _e949 = bgLens_f((&param_256), (&param_257));
l2_ = (_e949 * (_e934 * (1f - _e935)));
let _e954 = (0.3f + (0.7f * _e821));
let _e955 = (mix(vec3<f32>(1.3f, 0.4f, 0.03f), vec3<f32>(0.75f, 0.15f, 0.01f), vec3(_e869)) * _e954);
phi_5732_ = _e955;
if _e704 {
phi_5732_ = mix(_e955, (mix(_e693, _e689, vec3<f32>(0.3f, 0.3f, 0.3f)) * _e954), _e827);
}
let _e960 = phi_5732_;
let _e961 = bgFrost;
phi_5738_ = _e960;
if (_e961 > 0f) {
let _e964 = bgFrost;
phi_5738_ = mix(_e960, (vec3<f32>(0.55f, 0.68f, 0.78f) * _e821), vec3(_e964));
}
let _e968 = phi_5738_;
let _e970 = l1_[0u];
let _e974 = l2_[0u];
let _e980 = l1_[1u];
let _e983 = l2_[1u];
let _e988 = l1_[2u];
let _e991 = l2_[2u];
phi_5743_ = (((mix(mix(_e803, (_e797 * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e793 * 1.3f))), vec3((0.5f * _e799))), mix(mix(vec3<f32>(1.3f, 0.4f, 0.035f), (_e693 * 1.3f), _e827), vec3<f32>(0.8f, 0.95f, 1.05f), vec3(_e829)), vec3(((0.4f * (1f - _e832)) * _e837))) * mix(vec3<f32>(1f, 1f, 1f), mix(mix(vec3<f32>(0.15f, 0.045f, 0.025f), (vec3<f32>(0.06f, 0.06f, 0.06f) + (_e685 * 0.25f)), _e827), vec3<f32>(0.95f, 1.05f, 1.15f), vec3(_e873)), vec3(max(_e869, (exp((_e856 * -1.6f)) * (0.25f + (0.75f * clamp((_e852 * 2.4f), 0f, 1f)))))))) * ((1f - (0.7f * _e970)) * (1f - (0.75f * _e974)))) + ((_e968 * ((0.6f * _e980) + (0.4f * _e983))) + (vec3<f32>(0.9f, 0.6f, 0.3f) * (0.5f * (_e988 + _e991)))));
phi_5739_ = 0i;
loop {
let _e999 = phi_5743_;
let _e1001 = phi_5739_;
local_18 = _e999;
local_20 = _e999;
if (_e1001 < 3i) {
let _e1003 = f32(_e1001);
let _e1005 = given.uTime;
let _e1014 = (0.5f + (0.5f * sin((((_e1005 * (0.16f + (0.03f * _e1003))) + (_e1003 * 2.2f)) + 0.6f))));
let _e1026 = vec2<f32>((((0.33f - ((0.17f * _e1003) * _e1003)) + (0.09f * _e1003)) * _e552), ((-0.14f + (0.27f * _e1003)) - ((0.16f * _e1003) * _e1003)));
let _e1027 = (*p_10);
let _e1029 = (*p_10);
if (dot((_e1027 - _e1026), (_e1029 - _e1026)) > 0.004f) {
phi_5786_ = _e999;
continue;
}
let _e1033 = (*p_10);
param_258 = (((_e1033 - _e1026) + (_e577 * 0.006f)) / vec2(((0.034f - (0.007f * _e1003)) * (0.75f + (0.25f * _e1014)))));
param_259 = 0.2f;
let _e1044 = bgLens_f((&param_258), (&param_259));
let _e1050 = bgBare;
l = (((_e1044 * (0.4f + (0.6f * _e1014))) * smoothstep(0.02f, 0.09f, _e587)) * (1f - _e1050));
let _e1054 = l[0u];
let _e1059 = l[1u];
let _e1063 = l[2u];
phi_5786_ = ((_e999 * (1f - (0.75f * _e1054))) + (((_e968 * _e1059) * 0.6f) + ((vec3<f32>(0.9f, 0.7f, 0.4f) * _e1063) * 0.4f)));
continue;
} else {
break;
}
continuing {
let _e1069 = phi_5786_;
phi_5743_ = _e1069;
phi_5739_ = (_e1001 + 1i);
}
}
let _e1071 = f1_;
let _e1084 = bgBare;
let _e1087 = bgClean;
let _e1090 = (_e587 - ((((max((0.5f - (length(_e1071.xy) * 0.5f)), 0f) * 0.03f) + (max((0.5f - (length(_e948) * 0.5f)), 0f) * 0.018f)) * (1f - _e1084)) * (1f - _e1087)));
let _e1091 = (_e1090 + 0.006f);
let _e1093 = n2_1[0u];
let _e1099 = n1_1[1u];
param_260 = ((0.034f + (0.05f * max((_e1093 + 0.1f), 0f))) + (0.03f * _e1099));
param_261 = 0.006f;
param_262 = _e1091;
let _e1102 = bgS_f((&param_260), (&param_261), (&param_262));
let _e1103 = bgBare;
let _e1105 = (_e1102 * (1f - _e1103));
let _e1106 = bgFrost;
let _e1489 = local_20;
phi_5745_ = _e1489;
phi_5744_ = _e1105;
if (_e1106 > 0f) {
let _e1108 = (*p_10);
param_263 = (_e1108 * 60f);
let _e1110 = noise_f((&param_263));
let _e1114 = n2_1[1u];
let _e1118 = bgFrost;
let _e1119 = n2_1[0u];
param_264 = 0.1f;
param_265 = 0f;
param_266 = (_e1091 + (0.1f * _e1119));
let _e1122 = bgS_f((&param_264), (&param_265), (&param_266));
let _e1128 = local_18;
let _e1130 = bgFrost;
phi_5745_ = mix(_e1128, ((vec3<f32>(0.8f, 0.88f, 0.93f) * (0.55f + (0.6f * _e1110))) * (0.8f + (0.5f * _e1114))), vec3((_e1118 * max(_e1105, (0.6f * _e1122)))));
phi_5744_ = (_e1105 * (1f - _e1130));
}
let _e1134 = phi_5745_;
let _e1136 = phi_5744_;
let _e1138 = l2_[1u];
let _e1141 = l1_[1u];
let _e1146 = (_e1134 * (1f - ((0.97f * _e1136) * ((1f - (0.5f * _e1138)) - (0.4f * _e1141)))));
let _e1147 = bgBare;
phi_5746_ = _e1146;
if (_e1147 > 0f) {
let _e1149 = bgBare;
param_267 = 0.03f;
param_268 = 0f;
param_269 = _e1091;
let _e1151 = bgS_f((&param_267), (&param_268), (&param_269));
phi_5746_ = (_e1146 * (1f - ((0.35f * _e1149) * _e1151)));
}
let _e1156 = phi_5746_;
let _e1160 = (_e1156 * mix(_e821, (0.35f + (0.5f * _e821)), _e703));
let _e1161 = bgEmber;
phi_5747_ = _e1160;
if (_e1161 > 0f) {
let _e1163 = bgEmber;
phi_5747_ = (_e1160 * (1f - (0.88f * _e1163)));
}
let _e1168 = phi_5747_;
let _e1171 = bgFrost;
let _e1174 = bgBare;
let _e1177 = max(_e1091, 0f);
param_270 = 0.2f;
param_271 = 0f;
param_272 = _e587;
let _e1187 = bgS_f((&param_270), (&param_271), (&param_272));
let _e1190 = given.uMic;
let _e1196 = given.uTone;
let _e1202 = ((mix(vec3<f32>(1f, 0.84f, 0.55f), vec3<f32>(0.97f, 0.95f, 0.9f), vec3(_e1196)) * 2.2f) * (0.62f + (0.28f * _e821)));
let _e1205 = given.uOwn[2i];
phi_5748_ = _e1202;
if (_e1205 != 0f) {
let _e1207 = (*p_10);
param_273 = _e1207;
param_274 = _e1202;
let _e1208 = bgBeyond_f((&param_273), (&param_274));
phi_5748_ = _e1208;
}
let _e1210 = phi_5748_;
let _e1211 = bgEmber;
phi_5752_ = _e1210;
if (_e1211 > 0f) {
let _e1213 = bgEmber;
phi_5752_ = (_e1210 * (1f - (0.93f * _e1213)));
}
let _e1218 = phi_5752_;
let _e1220 = n2_1[1u];
let _e1224 = exp((min(_e1091, 0f) * (90f + (160f * _e1220))));
param_275 = -0.005f;
param_276 = -0.07f;
param_277 = _e1091;
let _e1225 = bgS_f((&param_275), (&param_276), (&param_277));
let _e1226 = bgBare;
phi_5754_ = _e1224;
if (_e1226 > 0f) {
let _e1228 = bgBare;
phi_5754_ = (_e1224 * (1f - _e1228));
}
let _e1232 = phi_5754_;
let _e1233 = (*px_1);
if (_e1091 < _e1233) {
let _e1235 = (*p_10);
param_278 = ((_e1235 * 13f) + (_e577 * 1.5f));
let _e1239 = noise_f((&param_278));
phi_5749_ = abs((_e1239 - 0.5f));
} else {
phi_5749_ = 1f;
}
let _e1243 = phi_5749_;
param_279 = 0.035f;
param_280 = 0.015f;
param_281 = _e1243;
let _e1244 = bgS_f((&param_279), (&param_280), (&param_281));
let _e1251 = bgFrost;
let _e1258 = bgFrost;
let _e1262 = bgBare;
let _e1267 = ((mix((_e1218 * vec3<f32>(1f, 0.86f, 0.66f)), _e1218, vec3(_e1225)) * mix(vec3<f32>(1f, 1f, 1f), mix(mix(vec3<f32>(1f, 0.36f, 0.05f), (_e696 * _e696), _e827), vec3<f32>(0.7f, 0.88f, 1f), vec3(_e1251)), vec3(clamp(_e1232, 0f, 1f)))) * mix(vec3<f32>(1f, 1f, 1f), mix(vec3<f32>(0.5f, 0.16f, 0.03f), vec3<f32>(0.7f, 0.85f, 0.95f), vec3(_e1258)), vec3((((_e1244 * smoothstep(-0.045f, -0.004f, _e1091)) * 0.9f) * (1f - _e1262)))));
let _e1270 = given.uOwn[6i];
phi_5760_ = _e1267;
if (_e1270 > 0f) {
let _e1274 = bgK;
let _e1278 = n1_1[1u];
let _e1280 = bgClean;
param_282 = _e1267;
param_283 = ((max((-0.006f - _e1090), 0f) / (0.026f * sqrt(_e1274))) + ((0.3f * _e1278) * (1f - _e1280)));
param_284 = (0.6f + (0.6f * _e821));
let _e1286 = bgSteps_f((&param_282), (&param_283), (&param_284));
phi_5760_ = _e1286;
}
let _e1288 = phi_5760_;
let _e1289 = (*px_1);
let _e1291 = (*px_1);
param_285 = _e1291;
param_286 = -(_e1289);
param_287 = _e1091;
let _e1292 = bgS_f((&param_285), (&param_286), (&param_287));
let _e1297 = given.uKind[4i];
let _e1301 = given.uHits;
let _e1306 = bgHitD;
let _e1308 = bgHitD;
let _e1313 = abs(_e1091);
param_288 = 0.3f;
param_289 = 0.1f;
let _e1318 = bgHitD;
param_290 = _e1318;
let _e1319 = bgS_f((&param_288), (&param_289), (&param_290));
let _e1325 = given.uCue;
let _e1327 = (*p_10);
let _e1328 = (*p_10);
let _e1329 = dot(_e1327, _e1328);
let _e1334 = ((mix((_e1168 + ((((mix(mix(vec3<f32>(0.75f, 0.16f, 0.015f), (_e693 * 0.6f), _e827), vec3<f32>(0.2f, 0.3f, 0.36f), vec3(_e1171)) * (1f - _e1174)) * ((0.5f * exp((_e1177 * -110f))) + (0.1f * exp((_e1177 * -8f))))) * _e1187) * (0.6f + (0.6f * _e1190)))), _e1288, vec3(_e1292)) + (((vec3<f32>(1.6f, 0.6f, 0.1f) + (_e1297 * 0.5f)) * _e1301) * (((1f + (2.2f * pow(_e1301, 4f))) * exp(((-(_e1306) * _e1308) * 120f))) + ((0.8f * exp((_e1313 * -50f))) * _e1319)))) + ((vec3<f32>(1.3f, 0.5f, 0.1f) * _e1325) * exp((_e1329 * -30f))));
let _e1335 = bgEmber;
phi_5761_ = _e1334;
if (_e1335 > 0f) {
let _e1337 = (*p_10)[0u];
let _e1340 = (*p_10)[1u];
let _e1343 = given.uTime;
param_291 = vec2<f32>(((_e1337 * 9f) + 3f), ((_e1340 * 9f) - (_e1343 * 0.07f)));
let _e1347 = noise_f((&param_291));
let _e1348 = (*p_10);
param_292 = ((_e1348 * 23f) + vec2((_e1343 * 0.05f)));
let _e1353 = noise_f((&param_292));
let _e1355 = bgEmber;
let _e1371 = given.uLevel;
phi_5761_ = (_e1334 + ((((((_e1297 * _e1297) * vec3<f32>(1.6f, 0.6f, 0.25f)) + vec3<f32>(0.5f, 0.06f, 0f)) * _e1355) * ((exp((_e1313 * -90f)) * (0.3f + (4f * (_e1347 * _e1353)))) + (0.12f * exp((_e1313 * -14f))))) * (0.7f + (0.6f * _e1371))));
}
let _e1377 = phi_5761_;
let _e1380 = given.uOwn[7i];
phi_5762_ = _e1377;
if (_e1380 < 0f) {
param_293 = _e1377;
let _e1382 = (*p_10);
param_294 = _e1382;
param_295 = _e1091;
let _e1383 = bgSmoke_f((&param_293), (&param_294), (&param_295));
phi_5762_ = _e1383;
}
let _e1385 = phi_5762_;
let _e1386 = (*p_10);
hp = (_e1386 - vec2<f32>((_e551 * 0.62921345f), -0.472f));
let _e1391 = hp[0u];
let _e1393 = hp[1u];
let _e1398 = hp[1u];
let _e1403 = bgNew;
let _e1406 = (*px_1);
param_296 = (0.0022f + _e1406);
param_297 = 0.0012f;
param_298 = (abs(((_e1391 + (0.05f * sin((_e1393 * 26f)))) - (_e1398 * 0.6f))) * 0.7407407f);
let _e1408 = bgS_f((&param_296), (&param_297), (&param_298));
param_299 = 0.13f;
param_300 = 0.11f;
let _e1410 = hp[1u];
param_301 = _e1410;
let _e1411 = bgS_f((&param_299), (&param_300), (&param_301));
let _e1415 = n2_1[0u];
param_302 = 0.004f;
param_303 = -0.01f;
param_304 = (_e648 + (0.006f * _e1415));
let _e1418 = bgS_f((&param_302), (&param_303), (&param_304));
let _e1419 = ((_e1385 * (1f - (((0.8f * (1f - _e1403)) * _e1408) * _e1411))) * _e1418);
phi_5779_ = _e1419;
if _e607 {
let _e1420 = (*p_10)[0u];
let _e1424 = (*p_10)[1u];
v_2 = (vec2<f32>((fract((_e1420 * 17.391304f)) - 0.5f), (fract((_e1424 * 2.9411764f)) - 0.5f)) * vec2<f32>(0.0575f, 0.34f));
let _e1431 = v_2[1u];
v_2[1u] = abs(_e1431);
let _e1433 = v_2;
v_2 = (abs(_e1433) - vec2<f32>(0.014f, 0.009f));
let _e1441 = bgEmber;
let _e1445 = (*px_1);
let _e1448 = v_2[0u];
let _e1449 = v_2[1u];
let _e1451 = (*px_1);
param_305 = _e1451;
param_306 = -(_e1445);
param_307 = max(_e1448, _e1449);
let _e1452 = bgS_f((&param_305), (&param_306), (&param_307));
param_308 = 0.4f;
param_309 = 0.9f;
param_310 = _e606;
let _e1454 = bgS_f((&param_308), (&param_309), (&param_310));
let _e1456 = (*p_10)[1u];
param_311 = 0.5f;
param_312 = 0.49f;
param_313 = abs(_e1456);
let _e1458 = bgS_f((&param_311), (&param_312), (&param_313));
phi_5779_ = (_e1419 + (((((((vec3<f32>(0.5f, 0.45f, 0.38f) * _e606) * mix(vec3<f32>(1f, 1f, 1f), (_e689 * 2f), _e827)) * _e821) * (1f - (0.8f * _e1441))) * _e1452) * _e1454) * _e1458));
}
let _e1462 = phi_5779_;
param_314 = (_e1462 + vec3<f32>(0.006f, 0.004f, 0.003f));
let _e1464 = screenOf_f((&param_314));
return _e1464;
}
fn render_f(p_11: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_315: vec2<f32>;
var param_316: f32;
var param_317: f32;
var param_318: vec2<f32>;
var param_319: f32;
var param_320: f32;
var phi_5841_: vec3<f32>;
let _e435 = given.uRes[1u];
let _e436 = (1f / _e435);
let _e439 = given.uRes[0u];
let _e442 = clamp(((0.5f * _e439) / _e435), 0.28f, 1.2f);
let _e445 = given.uOwn[0i];
bgK = exp2(-(_e445));
let _e450 = given.uOwn[1i];
bgClean = max(-(_e450), 0f);
let _e455 = given.uOwn[4i];
bgFrost = max(_e455, 0f);
bgBare = max(-(_e455), 0f);
let _e461 = given.uOwn[7i];
bgEmber = max(_e461, 0f);
let _e465 = given.uOwn[3i];
let _e469 = given.uOwn[6i];
let _e472 = bgEmber;
bgNew = max(max(abs(_e465), abs(_e469)), _e472);
let _e475 = given.uVar;
if (_e475 < 0.5f) {
let _e477 = (*p_11);
param_315 = _e477;
param_316 = _e436;
param_317 = _e442;
let _e478 = bgFilm_f((&param_315), (&param_316), (&param_317));
phi_5841_ = _e478;
} else {
let _e479 = (*p_11);
param_318 = _e479;
param_319 = _e436;
param_320 = _e442;
let _e480 = bgSheet_f((&param_318), (&param_319), (&param_320));
phi_5841_ = _e480;
}
let _e482 = phi_5841_;
return _e482;
}
fn worldStand_f(p_12: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_321: f32;
var phi_5842_: f32;
let _e430 = given.uStand[0u];
param_321 = _e430;
let _e431 = rot_f((&param_321));
let _e432 = (*p_12);
(*p_12) = (_e431 * _e432);
let _e436 = given.uBend[0u];
if (_e436 > 1.5f) {
let _e438 = (6.2831855f / _e436);
let _e439 = (*p_12);
let _e440 = length(_e439);
if (_e440 > 0.00001f) {
let _e443 = (*p_12)[1u];
let _e445 = (*p_12)[0u];
phi_5842_ = atan2(_e443, _e445);
} else {
phi_5842_ = 0f;
}
let _e448 = phi_5842_;
let _e455 = abs(((_e448 - (floor((_e448 / _e438)) * _e438)) - (3.1415927f / _e436)));
(*p_12) = (vec2<f32>(cos(_e455), sin(_e455)) * _e440);
}
let _e462 = given.uBend[1u];
let _e464 = (*p_12);
let _e465 = (*p_12);
let _e470 = (*p_12);
(*p_12) = (_e470 * max(0.2f, (1f + ((0.55f * _e462) * dot(_e464, _e465)))));
let _e474 = given.uBend[2u];
let _e477 = (*p_12)[1u];
let _e480 = given.uTime;
let _e484 = (*p_12)[1u];
let _e492 = (*p_12)[0u];
let _e497 = (*p_12)[0u];
let _e506 = (*p_12);
(*p_12) = (_e506 + (vec2<f32>((sin(((_e477 * 9f) + (_e480 * 0.53f))) + (0.6f * sin(((_e484 * 21f) - (_e480 * 0.71f))))), (sin(((_e492 * 8f) - (_e480 * 0.47f))) + (0.6f * sin(((_e497 * 19f) + (_e480 * 0.67f)))))) * (0.02f * _e474)));
let _e508 = (*p_12);
let _e511 = given.uStand[3u];
let _e515 = given.uStand;
return ((_e508 / vec2(_e511)) + _e515.yz);
}
fn main_1() {
var param_322: vec2<f32>;
var param_323: vec2<f32>;
var param_324: vec3<f32>;
var param_325: vec2<f32>;
var param_326: vec3<f32>;
var param_327: f32;
var param_328: vec3<f32>;
var param_329: vec2<f32>;
var phi_5678_: vec2<f32>;
var phi_5679_: vec3<f32>;
let _e435 = gl_FragCoord_1[0u];
let _e438 = given.uRes[1u];
let _e440 = gl_FragCoord_1[1u];
let _e442 = gl_FragCoord_1;
let _e447 = vec4<f32>(_e435, (_e438 - _e440), _e442.z, _e442.w).xy;
let _e449 = given.uRes;
let _e453 = ((_e447 - (_e449 * 0.5f)) / vec2(_e438));
let _e455 = given.uSize;
let _e458 = (_e453 / vec2((0.5f + _e455)));
let _e460 = given.uWorld;
let _e461 = (_e460 > 0.5f);
phi_5678_ = _e458;
if _e461 {
param_322 = _e458;
let _e462 = worldStand_f((&param_322));
phi_5678_ = _e462;
}
let _e464 = phi_5678_;
param_323 = _e464;
let _e465 = render_f((&param_323));
let _e466 = max(_e465, vec3<f32>(0f, 0f, 0f));
phi_5679_ = _e466;
if _e461 {
param_324 = _e466;
param_325 = _e453;
let _e467 = worldColour_f((&param_324), (&param_325));
phi_5679_ = _e467;
}
let _e469 = phi_5679_;
param_326 = _e469;
let _e471 = given.uHue;
param_327 = _e471;
let _e472 = hueShift_f((&param_326), (&param_327));
param_328 = _e472;
let _e473 = grade_f((&param_328));
let _e475 = given.uTime;
param_329 = (_e447 + vec2((fract(_e475) * 91.7f)));
let _e480 = hash21_f((&param_329));
let _e485 = clamp((_e473 + vec3(((_e480 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e485.x, _e485.y, _e485.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
