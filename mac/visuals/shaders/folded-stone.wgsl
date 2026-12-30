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
var<private> FSFOLDS: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> FSLAST: f32;
var<private> FSDEEP: i32;
var<private> FSROUND: f32;
var<private> FSBIG: f32;
var<private> FSBALL: f32;
var<private> FSBORE: f32;
var<private> FSROOF: f32;
var<private> FSDAY: f32;
var<private> FSMOON: f32;
var<private> FSWET: f32;
var<private> FSSNOW: f32;
var<private> FSBARE: f32;
var<private> FSLIT: f32;
var<private> FSDRAW: vec3<f32>;
var<private> FSOTHER: bool;
var<private> FSSUN: vec3<f32>;
var<private> gTrap: f32;
var<private> gR1_: mat2x2<f32>;
var<private> gR2_: mat2x2<f32>;
var<private> fsSky: vec3<f32>;
var<private> fsCore: vec3<f32>;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e309 = (*p);
(*p) = fract((_e309 * vec2<f32>(105.354f, 406.228f)));
let _e312 = (*p);
let _e313 = (*p);
let _e316 = (*p);
(*p) = (_e316 + vec2(dot(_e312, (_e313 + vec2<f32>(47.04f, 47.04f)))));
let _e320 = (*p)[0u];
let _e322 = (*p)[1u];
return fract((_e320 * _e322));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e309 = (*c);
let _e317 = (*c)[2u];
let _e321 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e309.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e321)) * _e317);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e311 = (*c_1);
let _e316 = (*c_1);
let _e322 = (*c_1)[2u];
let _e324 = (*c_1)[1u];
let _e327 = mix(vec4<f32>(_e311.z, _e311.y, -1f, 0.6666667f), vec4<f32>(_e316.y, _e316.z, 0f, -0.33333334f), vec4(step(_e322, _e324)));
q = _e327;
let _e330 = (*c_1)[0u];
let _e335 = (*c_1)[0u];
let _e340 = q[0u];
let _e341 = (*c_1)[0u];
r = mix(vec4<f32>(_e327.x, _e327.y, _e327.w, _e330), vec4<f32>(_e335, _e327.y, _e327.z, _e327.x), vec4(step(_e340, _e341)));
let _e346 = r[0u];
let _e348 = r[3u];
let _e350 = r[1u];
let _e352 = (_e346 - min(_e348, _e350));
let _e354 = r[2u];
let _e355 = r[3u];
let _e356 = r[1u];
let _e363 = r[0u];
let _e366 = r[0u];
return vec3<f32>(abs((_e354 + ((_e355 - _e356) / ((6f * _e352) + 0.000001f)))), (_e352 / (_e363 + 0.000001f)), _e366);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_3412_: bool;
let _e313 = given.uCalm;
let _e314 = (_e313 <= 0f);
phi_3412_ = _e314;
if _e314 {
let _e316 = given.uPull;
phi_3412_ = (_e316 <= 0f);
}
let _e319 = phi_3412_;
if _e319 {
let _e320 = (*c_2);
return _e320;
}
let _e321 = (*c_2);
param = _e321;
let _e322 = gradeToHsv_f((&param));
h = _e322;
let _e324 = given.uArcMid;
let _e326 = given.uArcWide;
let _e328 = h[0u];
let _e336 = h[1u];
let _e339 = h[2u];
param_1 = vec3<f32>(fract((_e324 + (_e326 * sin((6.2831855f * (_e328 - 0.32f)))))), (_e336 * 0.9f), _e339);
let _e341 = gradeToRgb_f((&param_1));
let _e342 = (*c_2);
let _e344 = given.uPull;
(*c_2) = mix(_e342, _e341, vec3(_e344));
let _e347 = (*c_2);
let _e349 = (*c_2);
(*c_2) = mix(_e349, vec3(dot(_e347, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e313));
let _e353 = min(_e313, 0.5f);
let _e354 = (*c_2);
return ((_e354 * (1f - (0.2f * _e353))) + vec3((0.024f * _e353)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e310 = (*turn);
let _e311 = (_e310 * 6.2831855f);
let _e312 = cos(_e311);
let _e313 = (*c_3);
let _e315 = (*c_3);
let _e320 = (*c_3);
return (((_e313 * _e312) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e315) * sin(_e311))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e320)) * (1f - _e312)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e309 = (*c_4);
return dot(_e309, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4105_: f32;
var phi_4106_: vec3<f32>;
var phi_4107_: f32;
let _e313 = (*c_5);
let _e317 = given.uTouch[0u];
(*c_5) = (min(_e313, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e317)));
let _e321 = (*c_5);
let _e324 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e321, vec3((1f + (select(1.1f, 0.7f, (_e324 < 0f)) * _e324)))), vec3<f32>(0f, 0f, 0f));
let _e332 = (*c_5);
param_2 = _e332;
let _e333 = worldLight_f((&param_2));
let _e336 = given.uTouch[3u];
phi_4105_ = _e333;
if (_e336 > 0f) {
let _e338 = (*c_5);
(*c_5) = max((_e338 + vec3((_e336 * (1f - (2f * min(_e333, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e346 = (*c_5);
param_3 = _e346;
let _e347 = worldLight_f((&param_3));
phi_4105_ = _e347;
}
let _e349 = phi_4105_;
let _e351 = given.uToned;
if (_e351 > 0f) {
let _e353 = clamp(_e349, 0f, 1f);
if (_e353 < 0.5f) {
let _e357 = given.uTones[0i];
let _e360 = given.uTones[1i];
phi_4106_ = mix(_e357, _e360, vec3(smoothstep(0f, 0.5f, _e353)));
} else {
let _e366 = given.uTones[1i];
let _e369 = given.uTones[2i];
phi_4106_ = mix(_e366, _e369, vec3(smoothstep(0.5f, 1f, _e353)));
}
let _e374 = phi_4106_;
let _e375 = (*c_5);
(*c_5) = mix(_e375, _e374, vec3(_e351));
}
let _e378 = (*c_5);
param_4 = _e378;
let _e379 = worldLight_f((&param_4));
let _e381 = (*c_5);
let _e384 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e379), _e381, vec3((1f + (select(1.2f, 1f, (_e384 < 0f)) * _e384)))), vec3<f32>(0f, 0f, 0f));
let _e394 = given.uMist[3u];
if (_e394 > 0f) {
let _e397 = (*p_1)[1u];
let _e399 = clamp((0.5f + _e397), 0f, 1f);
let _e401 = given.uMistFrom;
if (_e401 < 0f) {
phi_4107_ = mix(1f, (1f - _e399), -(_e401));
} else {
phi_4107_ = mix(1f, _e399, _e401);
}
let _e408 = phi_4107_;
let _e409 = (*c_5);
let _e411 = given.uMist;
(*c_5) = mix(_e409, _e411.xyz, vec3(clamp((_e394 * mix(1f, (1.4f * _e408), abs(_e401))), 0f, 1f)));
}
let _e420 = (*c_5);
let _e422 = given.uEdge;
let _e423 = (*p_1);
return (_e420 * (1f - (_e422 * smoothstep(0.3f, 1.05f, length((_e423 * vec2<f32>(0.8f, 1.1f)))))));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e309 = (*light);
(*light) = max(_e309, vec3<f32>(0f, 0f, 0f));
let _e311 = (*light);
let _e312 = (*light);
let _e316 = (*light);
(*light) = ((_e311 * (vec3<f32>(1f, 1f, 1f) + (_e312 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e316));
let _e319 = (*light);
return pow(_e319, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e314 = (*p_2);
let _e315 = floor(_e314);
let _e316 = (*p_2);
let _e317 = fract(_e316);
f = ((_e317 * _e317) * (vec2<f32>(3f, 3f) - (_e317 * 2f)));
param_5 = _e315;
let _e322 = hash21_f((&param_5));
param_6 = (_e315 + vec2<f32>(1f, 0f));
let _e324 = hash21_f((&param_6));
let _e326 = f[0u];
param_7 = (_e315 + vec2<f32>(0f, 1f));
let _e329 = hash21_f((&param_7));
param_8 = (_e315 + vec2<f32>(1f, 1f));
let _e331 = hash21_f((&param_8));
let _e332 = f[0u];
let _e335 = f[1u];
return mix(mix(_e322, _e324, _e326), mix(_e329, _e331, _e332), _e335);
}
fn fsGround_f(at: ptr<function, vec3<f32>>, back: ptr<function, vec3<f32>>, power: ptr<function, f32>, sh: ptr<function, f32>) -> vec3<f32> {
var param_9: vec2<f32>;
let _e313 = (*at);
param_9 = (_e313.xz * 18f);
let _e316 = noise_f((&param_9));
let _e317 = (*at);
let _e319 = (*at);
let _e321 = dot(_e317.xz, _e319.xz);
let _e322 = (*at);
let _e326 = FSSNOW;
let _e329 = given.uKind[1i];
let _e331 = FSMOON;
let _e335 = fsCore;
let _e338 = (*power);
let _e349 = FSMOON;
let _e354 = (*at);
let _e357 = FSDRAW;
let _e364 = fsSky;
let _e365 = fsSky;
let _e369 = FSSNOW;
let _e372 = (*sh);
let _e383 = given.uLevel;
let _e387 = FSDAY;
let _e390 = (*back);
let _e391 = FSDAY;
return mix(mix(((((_e329 * _e329) * (0.02f + (_e331 * 0.12f))) + ((((((_e335 * mix(vec3<f32>(1f, 1f, 1f), _e329, vec3<f32>(0.6f, 0.6f, 0.6f))) * _e338) * 0.55f) / vec3((0.5f + ((_e321 * _e321) * 0.35f)))) * (0.8f + (0.4f * _e316))) * (1f - _e349))) * _e326), ((((mix(_e364, (_e365 * mix(vec3<f32>(1f, 1f, 1f), (_e329 * 1.6f), vec3<f32>(0.4f, 0.4f, 0.4f))), vec3(_e369)) * (0.5f + (0.85f * _e372))) * (0.72f + (0.28f * smoothstep(0f, 0.5f, length(max((abs(_e354.xz) - (_e357.xz * 0.9f)), vec2<f32>(0f, 0f))))))) * (0.97f + (0.06f * _e316))) * (0.85f + (0.3f * _e383))), vec3(_e387)), _e390, vec3((smoothstep(2f, 9f, length(_e322.xz)) * max(_e391, 0.6f))));
}
fn rich_f(c_6: ptr<function, vec3<f32>>, k: ptr<function, f32>) -> vec3<f32> {
let _e310 = (*c_6);
let _e313 = (*c_6);
let _e314 = (*k);
return max(mix(vec3(dot(_e310, vec3<f32>(0.33f, 0.33f, 0.33f))), _e313, vec3(_e314)), vec3<f32>(0f, 0f, 0f));
}
fn kindColour_f(k_1: ptr<function, f32>) -> vec3<f32> {
let _e309 = (*k_1);
(*k_1) = clamp(_e309, 0f, 4f);
let _e311 = (*k_1);
let _e313 = i32(floor(_e311));
let _e316 = given.uKind[_e313];
let _e321 = given.uKind[min((_e313 + 1i), 4i)];
let _e322 = (*k_1);
return mix(_e316, _e321, vec3(fract(_e322)));
}
fn band_f(x: ptr<function, f32>) -> f32 {
let _e309 = (*x);
let _e311 = (clamp(_e309, 0f, 1f) * 15f);
let _e313 = i32(floor(_e311));
let _e316 = given.uBands[_e313];
let _e321 = given.uBands[min((_e313 + 1i), 15i)];
return mix(_e316, _e321, fract(_e311));
}
fn windows_f(pos: ptr<function, vec3<f32>>, n: ptr<function, vec3<f32>>, size: ptr<function, f32>) -> vec3<f32> {
var an: vec3<f32>;
var f_1: vec2<f32>;
var param_10: vec2<f32>;
var param_11: vec2<f32>;
var param_12: f32;
var param_13: f32;
var param_14: vec3<f32>;
var param_15: f32;
var phi_906_: bool;
var phi_3630_: vec2<f32>;
var phi_3631_: vec2<f32>;
var phi_3632_: f32;
let _e319 = (*n);
an = abs(_e319);
let _e322 = an[0u];
let _e324 = an[1u];
let _e325 = (_e322 > _e324);
phi_906_ = _e325;
if _e325 {
let _e326 = an[0u];
let _e328 = an[2u];
phi_906_ = (_e326 > _e328);
}
let _e331 = phi_906_;
if _e331 {
let _e332 = (*pos);
phi_3631_ = _e332.yz;
} else {
let _e334 = an[1u];
let _e336 = an[2u];
if (_e334 > _e336) {
let _e338 = (*pos);
phi_3630_ = _e338.xz;
} else {
let _e340 = (*pos);
phi_3630_ = _e340.xy;
}
let _e343 = phi_3630_;
phi_3631_ = _e343;
}
let _e345 = phi_3631_;
let _e346 = (*size);
let _e347 = (_e345 * _e346);
let _e348 = floor(_e347);
f_1 = (fract(_e347) - vec2<f32>(0.5f, 0.5f));
param_10 = (_e348 + vec2<f32>(3.7f, 3.7f));
let _e352 = hash21_f((&param_10));
param_11 = ((_e348 * 1.7f) + vec2<f32>(11f, 11f));
let _e355 = hash21_f((&param_11));
let _e357 = f_1[0u];
let _e361 = f_1[1u];
let _e366 = given.uLevel;
let _e369 = FSLIT;
let _e374 = (*pos);
let _e380 = fract(((floor(dot(_e374, vec3<f32>(0.6f, 0.9f, 1.5f))) * 0.125f) + (0.16f * _e355)));
param_12 = _e380;
let _e381 = band_f((&param_12));
param_13 = (_e380 * 4f);
let _e383 = kindColour_f((&param_13));
param_14 = _e383;
param_15 = 1.8f;
let _e384 = rich_f((&param_14), (&param_15));
let _e390 = FSLIT;
let _e397 = FSBARE;
let _e400 = FSSNOW;
if (_e400 > 0f) {
let _e402 = FSSNOW;
let _e404 = (*n)[1u];
phi_3632_ = (1f - (_e402 * smoothstep(0.2f, 0.6f, _e404)));
} else {
phi_3632_ = 1f;
}
let _e409 = phi_3632_;
return ((((((_e384 * (smoothstep(0.34f, 0.26f, abs(_e357)) * smoothstep(0.4f, 0.32f, abs(_e361)))) * smoothstep(0f, 0.06f, (((0.16f + (0.3f * _e366)) + (0.9f * _e369)) - _e352))) * ((0.04f + ((2.4f * _e381) * _e381)) + (0.4f * _e390))) * (0.5f + (0.5f * _e355))) * (1f - _e397)) * _e409);
}
fn fsLine_f(y: ptr<function, f32>) -> f32 {
let _e309 = (*y);
let _e310 = floor(_e309);
let _e311 = (*y);
let _e312 = (_e311 - _e310);
let _e313 = (_e310 * 12.99f);
return mix(fract((sin(_e313) * 437.5f)), fract((sin((_e313 + 12.99f)) * 437.5f)), ((_e312 * _e312) * (3f - (2f * _e312))));
}
fn stone_f(pos_1: ptr<function, vec3<f32>>, grain: ptr<function, f32>) -> vec3<f32> {
var param_16: f32;
var param_17: f32;
var param_18: f32;
let _e314 = (*pos_1)[1u];
let _e318 = (*pos_1)[0u];
let _e321 = (*pos_1)[2u];
let _e329 = (*pos_1)[2u];
let _e331 = (*pos_1)[0u];
let _e336 = ((((_e314 * 3.2f) + 0.45f) + (0.28f * sin(((_e318 * 2.3f) + (1.3f * sin((_e321 * 1.9f))))))) + (0.17f * sin(((_e329 * 4.1f) + (_e331 * 1.7f)))));
let _e339 = given.uKind[0i];
let _e342 = given.uKind[1i];
param_16 = (_e336 * 1.7f);
let _e344 = fsLine_f((&param_16));
let _e350 = given.uKind[2i];
param_17 = ((_e336 * 4.1f) + 40f);
let _e353 = fsLine_f((&param_17));
let _e356 = mix(mix(_e339, _e342, vec3(smoothstep(0.3f, 0.7f, _e344))), _e350, vec3(smoothstep(0.66f, 0.78f, _e353)));
let _e358 = (*grain);
param_18 = fract(((_e336 * 0.13f) + 8f));
let _e365 = band_f((&param_18));
return (((_e356 * _e356) * (0.78f + (0.4f * _e358))) * (0.8f + (0.9f * _e365)));
}
fn fsStuff_f(col: ptr<function, vec3<f32>>, pos_2: ptr<function, vec3<f32>>, n_1: ptr<function, vec3<f32>>, ao: ptr<function, f32>, sun: ptr<function, f32>, side: ptr<function, f32>, warm: ptr<function, f32>, lamp: ptr<function, vec3<f32>>) -> vec3<f32> {
var param_19: vec2<f32>;
var param_20: vec3<f32>;
var param_21: f32;
let _e319 = (*pos_2);
let _e323 = (*pos_2)[2u];
param_19 = ((_e319.xy * vec2<f32>(26f, 29f)) + vec2((_e323 * 23f)));
let _e327 = noise_f((&param_19));
let _e328 = (*pos_2);
param_20 = _e328;
param_21 = _e327;
let _e329 = stone_f((&param_20), (&param_21));
let _e332 = given.uKind[1i];
let _e334 = mix(vec3<f32>(0.9f, 0.9f, 0.9f), (_e332 * 1.15f), vec3<f32>(0.45f, 0.45f, 0.45f));
let _e335 = (*col);
let _e336 = (*side);
let _e338 = (*side);
let _e341 = (*ao);
let _e344 = given.uLevel;
let _e348 = FSMOON;
let _e352 = (*lamp);
let _e353 = (*warm);
let _e358 = FSBARE;
let _e359 = FSDAY;
(*col) = mix(_e335, (_e329 * (vec3(((((0.05f + ((0.75f * _e336) * _e338)) * _e341) * (0.5f + (0.7f * _e344))) * (1f - (0.75f * _e348)))) + (_e352 * _e353))), vec3(max(_e358, _e359)));
let _e363 = FSSNOW;
let _e365 = (*n_1)[1u];
let _e370 = (_e363 * smoothstep(0.25f, 0.7f, (_e365 + (0.3f * (_e327 - 0.5f)))));
let _e373 = (*col);
let _e374 = (*ao);
let _e378 = FSMOON;
let _e384 = (*warm);
let _e385 = (*lamp);
let _e388 = FSDAY;
(*col) = mix(_e373, ((_e334 * (0.08f + (((0.34f * _e374) * (0.6f + _e344)) * (1f - (0.6f * _e378))))) + (_e385 * _e384)), vec3((_e370 * (1f - _e388))));
let _e393 = (*col);
let _e394 = (*sun);
let _e399 = fsSky;
let _e400 = (*n_1)[1u];
let _e405 = (*ao);
let _e410 = FSDAY;
return mix(_e393, (mix(_e329, _e334, vec3(_e370)) * ((((vec3<f32>(2.6f, 2.4f, 2.1f) * _e394) * (0.72f + (0.5f * _e344))) + (((_e399 * (0.55f + (0.45f * _e400))) * 0.9f) * _e405)) + vec3<f32>(0.12f, 0.12f, 0.12f))), vec3(_e410));
}
fn fsHill_f(x_1: ptr<function, f32>) -> f32 {
let _e309 = (*x_1);
(*x_1) = (abs((fract(_e309) - 0.5f)) * 2f);
let _e314 = (*x_1);
let _e315 = (*x_1);
let _e317 = (*x_1);
return ((_e314 * _e315) * (3f - (2f * _e317)));
}
fn fsBox_f(p_3: ptr<function, vec3<f32>>, s: ptr<function, f32>) -> f32 {
var b: vec3<f32>;
let _e311 = (*p_3);
let _e313 = FSROUND;
let _e316 = (abs(_e311) - vec3((1f - _e313)));
b = _e316;
let _e320 = b[0u];
let _e322 = b[1u];
let _e324 = b[2u];
let _e329 = FSROUND;
let _e331 = (*s);
return (((length(max(_e316, vec3<f32>(0f, 0f, 0f))) + min(max(_e320, max(_e322, _e324)), 0f)) - _e329) / _e331);
}
fn mapd_f(p_4: ptr<function, vec3<f32>>) -> f32 {
var w: vec3<f32>;
var param_22: vec3<f32>;
var param_23: f32;
var b_1: vec3<f32>;
var param_24: vec3<f32>;
var param_25: f32;
var param_26: f32;
var param_27: f32;
var param_28: f32;
var phi_3602_: f32;
var phi_3600_: vec3<f32>;
var phi_3598_: f32;
var phi_3597_: i32;
var phi_3628_: f32;
var phi_3623_: vec3<f32>;
var local: f32;
var local_1: f32;
var phi_3603_: f32;
var local_2: vec3<f32>;
var local_3: f32;
var phi_3604_: f32;
var phi_3605_: f32;
var phi_3606_: f32;
var phi_3608_: f32;
var phi_3607_: f32;
var local_4: f32;
var local_5: vec3<f32>;
var local_6: f32;
let _e318 = (*p_4);
w = _e318;
let _e320 = given.uVar;
let _e321 = (_e320 > 0.5f);
if _e321 {
let _e322 = (*p_4);
let _e323 = (_e322 + vec3<f32>(1f, 1f, 1f));
(*p_4) = ((_e323 - (floor((_e323 / vec3<f32>(2f, 2f, 2f))) * vec3<f32>(2f, 2f, 2f))) - vec3<f32>(1f, 1f, 1f));
} else {
let _e331 = given.uOwn[2i];
if (_e331 < 0f) {
let _e333 = FSDRAW;
let _e334 = (*p_4);
(*p_4) = (_e334 / _e333);
}
}
let _e336 = (*p_4);
gTrap = 9f;
phi_3602_ = 1f;
phi_3600_ = _e336;
phi_3598_ = 1f;
phi_3597_ = 0i;
loop {
let _e338 = phi_3602_;
let _e340 = phi_3600_;
let _e342 = phi_3598_;
let _e344 = phi_3597_;
local = _e342;
local_1 = _e342;
local_2 = _e340;
local_3 = _e338;
let _e345 = FSDEEP;
if (_e344 < _e345) {
let _e347 = FSLAST;
phi_3628_ = _e338;
phi_3623_ = _e340;
if (_e347 < 1f) {
let _e349 = (*p_4);
phi_3628_ = _e342;
phi_3623_ = _e349;
}
let _e351 = phi_3628_;
let _e353 = phi_3623_;
let _e354 = (*p_4);
(*p_4) = abs(_e354);
let _e357 = (*p_4)[0u];
let _e359 = (*p_4)[1u];
local_4 = _e351;
local_5 = _e353;
if (_e357 < _e359) {
let _e361 = (*p_4);
(*p_4)[0u] = _e361.y;
(*p_4)[1u] = _e361.x;
}
let _e365 = (*p_4)[0u];
let _e367 = (*p_4)[2u];
if (_e365 < _e367) {
let _e369 = (*p_4);
(*p_4)[0u] = _e369.z;
(*p_4)[2u] = _e369.x;
}
let _e373 = (*p_4)[1u];
let _e374 = (*p_4)[2u];
if (_e373 < _e374) {
let _e376 = (*p_4);
(*p_4)[1u] = _e376.z;
(*p_4)[2u] = _e376.y;
}
let _e380 = gR1_;
let _e381 = (*p_4);
let _e383 = (_e380 * _e381.xy);
(*p_4)[0u] = _e383.x;
(*p_4)[1u] = _e383.y;
let _e386 = gR2_;
let _e387 = (*p_4);
let _e389 = (_e386 * _e387.yz);
(*p_4)[1u] = _e389.x;
(*p_4)[2u] = _e389.y;
let _e392 = (*p_4);
let _e393 = FSBIG;
let _e395 = FSBIG;
(*p_4) = ((_e392 * _e393) - vec3((_e395 - 1f)));
let _e399 = (*p_4)[2u];
let _e400 = FSBIG;
if (_e399 < (-0.5f * (_e400 - 1f))) {
let _e404 = FSBIG;
let _e406 = (*p_4)[2u];
(*p_4)[2u] = (_e406 + (_e404 - 1f));
}
let _e408 = FSBIG;
let _e410 = gTrap;
let _e411 = (*p_4)[0u];
let _e415 = (*p_4)[1u];
gTrap = min(_e410, (abs((abs(_e411) - 1f)) + abs((abs(_e415) - 1f))));
local_6 = (_e342 * _e408);
continue;
} else {
break;
}
continuing {
let _e514 = local_4;
phi_3602_ = _e514;
let _e517 = local_5;
phi_3600_ = _e517;
let _e520 = local_6;
phi_3598_ = _e520;
phi_3597_ = (_e344 + 1i);
}
}
let _e422 = FSROUND;
let _e424 = FSLAST;
if ((_e422 > 0f) || (_e424 < 1f)) {
let _e427 = (*p_4);
param_22 = _e427;
let _e429 = local;
param_23 = _e429;
let _e430 = fsBox_f((&param_22), (&param_23));
phi_3603_ = _e430;
} else {
let _e431 = (*p_4);
let _e433 = (abs(_e431) - vec3<f32>(1f, 1f, 1f));
b_1 = _e433;
let _e437 = b_1[0u];
let _e439 = b_1[1u];
let _e441 = b_1[2u];
let _e447 = local_1;
phi_3603_ = ((length(max(_e433, vec3<f32>(0f, 0f, 0f))) + min(max(_e437, max(_e439, _e441)), 0f)) / _e447);
}
let _e450 = phi_3603_;
let _e451 = FSLAST;
phi_3604_ = _e450;
if (_e451 < 1f) {
let _e454 = local_2;
param_24 = _e454;
let _e456 = local_3;
param_25 = _e456;
let _e457 = fsBox_f((&param_24), (&param_25));
let _e458 = FSLAST;
phi_3604_ = mix(_e457, _e450, _e458);
}
let _e461 = phi_3604_;
let _e464 = given.uOwn[2i];
phi_3606_ = _e461;
if (_e464 > 0f) {
if _e321 {
let _e466 = FSBORE;
phi_3605_ = (_e466 - length(_e318.xy));
} else {
let _e471 = FSBALL;
phi_3605_ = (length(_e318) - _e471);
}
let _e474 = phi_3605_;
phi_3606_ = max(_e461, _e474);
}
let _e477 = phi_3606_;
phi_3607_ = _e477;
if (_e464 < 0f) {
if _e321 {
let _e480 = w[1u];
let _e481 = FSROOF;
let _e484 = w[0u];
param_26 = ((_e484 * 0.21f) + 0.3f);
let _e487 = fsHill_f((&param_26));
let _e490 = w[2u];
param_27 = (_e490 * 0.17f);
let _e492 = fsHill_f((&param_27));
let _e495 = w[0u];
let _e497 = w[2u];
param_28 = ((_e495 * 0.4f) + (_e497 * 0.31f));
let _e500 = fsHill_f((&param_28));
phi_3608_ = max(_e477, (0.75f * (((_e480 - _e481) - ((0.5f * _e487) * _e492)) - (0.2f * _e500))));
} else {
let _e506 = FSDRAW[0u];
phi_3608_ = (_e477 * _e506);
}
let _e509 = phi_3608_;
phi_3607_ = _e509;
}
let _e511 = phi_3607_;
return _e511;
}
fn normalAt_f(p_5: ptr<function, vec3<f32>>, e: ptr<function, f32>) -> vec3<f32> {
var param_29: vec3<f32>;
var param_30: vec3<f32>;
var param_31: vec3<f32>;
var param_32: vec3<f32>;
var phi_3629_: vec3<f32>;
let _e314 = (*e);
let _e315 = (vec2<f32>(1f, -1f) * _e314);
let _e316 = _e315.xyy;
let _e317 = (*p_5);
param_29 = (_e317 + _e316);
let _e319 = mapd_f((&param_29));
let _e321 = _e315.yyx;
let _e322 = (*p_5);
param_30 = (_e322 + _e321);
let _e324 = mapd_f((&param_30));
let _e327 = _e315.yxy;
let _e328 = (*p_5);
param_31 = (_e328 + _e327);
let _e330 = mapd_f((&param_31));
let _e333 = _e315.xxx;
let _e334 = (*p_5);
param_32 = (_e334 + _e333);
let _e336 = mapd_f((&param_32));
let _e338 = ((((_e316 * _e319) + (_e321 * _e324)) + (_e327 * _e330)) + (_e333 * _e336));
if (dot(_e338, _e338) > 0f) {
phi_3629_ = normalize(_e338);
} else {
phi_3629_ = vec3<f32>(0f, 1f, 0f);
}
let _e343 = phi_3629_;
return _e343;
}
fn fsAir_f(rd: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e309 = fsSky;
let _e311 = (*rd)[1u];
let _e318 = given.uLevel;
return ((_e309 * mix(1.5f, 1f, clamp(((_e311 * 0.5f) + 0.5f), 0f, 1f))) * (0.85f + (0.3f * _e318)));
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e309 = (*a);
let _e310 = cos(_e309);
let _e311 = (*a);
let _e312 = sin(_e311);
return mat2x2<f32>(vec2<f32>(_e310, -(_e312)), vec2<f32>(_e312, _e310));
}
fn fbm_f(p_6: ptr<function, vec2<f32>>) -> f32 {
var param_33: vec2<f32>;
var param_34: f32;
var phi_3596_: f32;
var phi_3595_: f32;
var phi_3594_: i32;
var local_7: f32;
var local_8: f32;
var local_9: f32;
phi_3596_ = 0.5f;
phi_3595_ = 0f;
phi_3594_ = 0i;
loop {
let _e312 = phi_3596_;
let _e314 = phi_3595_;
let _e316 = phi_3594_;
local_7 = _e314;
if (_e316 < 5i) {
let _e318 = (*p_6);
param_33 = _e318;
let _e319 = noise_f((&param_33));
param_34 = 0.5f;
let _e322 = rot_f((&param_34));
let _e323 = (*p_6);
(*p_6) = (((_e322 * _e323) * 2.02f) + vec2<f32>(7.1f, 7.1f));
local_8 = (_e312 * 0.5f);
local_9 = (_e314 + (_e312 * _e319));
continue;
} else {
break;
}
continuing {
let _e333 = local_8;
phi_3596_ = _e333;
let _e336 = local_9;
phi_3595_ = _e336;
phi_3594_ = (_e316 + 1i);
}
}
let _e330 = local_7;
return _e330;
}
fn fsDisc_f(p_7: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_35: vec2<f32>;
var param_36: f32;
let _e311 = (*p_7);
let _e313 = length((_e311 - vec2<f32>(0f, 0.03f)));
let _e314 = fsSky;
let _e316 = given.uLevel;
let _e322 = (*p_7);
param_35 = ((_e322 * 5f) + vec2<f32>(3f, 3f));
let _e325 = fbm_f((&param_35));
param_36 = (_e313 * 1.6f);
let _e329 = band_f((&param_36));
let _e333 = given.uHits;
let _e336 = ((_e313 - 0.6f) + (0.5f * _e333));
let _e344 = max((_e313 - 0.57f), 0f);
let _e351 = FSMOON;
let _e355 = given.uKind[0i];
let _e357 = given.uDrone;
let _e361 = given.uKind[1i];
let _e363 = given.uPad;
let _e367 = FSMOON;
return ((((_e314 * (0.8f + (0.5f * _e316))) * (((smoothstep(0.585f, 0.57f, _e313) * 1.35f) * (((0.8f + (0.22f * _e325)) + (0.3f * _e329)) + (_e333 * exp(((-120f * _e336) * _e336))))) + (0.28f * exp((_e344 * -4.5f))))) * _e351) + ((((((_e355 * _e357) + (_e361 * _e363)) * 0.35f) * _e367) * exp((_e344 * -2.5f))) * smoothstep(0.57f, 0.59f, _e313)));
}
fn render_f(p_8: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_37: f32;
var param_38: f32;
var pr: vec2<f32>;
var ro: vec3<f32>;
var fw: vec3<f32>;
var param_39: f32;
var param_40: f32;
var rd_1: vec3<f32>;
var param_41: vec2<f32>;
var param_42: vec3<f32>;
var param_43: vec3<f32>;
var param_44: vec3<f32>;
var pos_3: vec3<f32>;
var n_2: vec3<f32>;
var param_45: vec3<f32>;
var param_46: f32;
var param_47: vec3<f32>;
var param_48: vec3<f32>;
var param_49: vec3<f32>;
var param_50: vec3<f32>;
var param_51: vec3<f32>;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: f32;
var param_56: vec3<f32>;
var param_57: vec3<f32>;
var param_58: vec3<f32>;
var param_59: f32;
var param_60: vec3<f32>;
var param_61: vec3<f32>;
var param_62: vec3<f32>;
var param_63: f32;
var param_64: f32;
var param_65: f32;
var param_66: f32;
var param_67: vec3<f32>;
var param_68: vec3<f32>;
var param_69: vec3<f32>;
var param_70: f32;
var param_71: vec3<f32>;
var param_72: vec3<f32>;
var param_73: f32;
var param_74: f32;
var param_75: vec3<f32>;
var phi_3633_: f32;
var phi_3634_: f32;
var phi_1661_: bool;
var phi_1662_: bool;
var phi_3635_: f32;
var phi_3715_: vec3<f32>;
var phi_4040_: vec3<f32>;
var phi_3967_: vec3<f32>;
var phi_3638_: i32;
var phi_1881_: bool;
var phi_3639_: f32;
var phi_3646_: bool;
var phi_3642_: f32;
var phi_3658_: f32;
var phi_3645_: bool;
var phi_3643_: f32;
var phi_3651_: i32;
var phi_3652_: i32;
var phi_3653_: i32;
var phi_3654_: i32;
var phi_3677_: f32;
var phi_3669_: f32;
var phi_3656_: f32;
var phi_3655_: i32;
var phi_3694_: bool;
var phi_3690_: f32;
var phi_3686_: f32;
var phi_3685_: i32;
var phi_3692_: bool;
var local_10: f32;
var phi_3720_: bool;
var phi_2133_: bool;
var phi_3721_: vec3<f32>;
var phi_3722_: f32;
var phi_3825_: vec3<f32>;
var phi_2182_: bool;
var phi_3727_: f32;
var phi_3736_: f32;
var phi_3778_: f32;
var phi_2232_: bool;
var phi_3745_: f32;
var phi_3743_: f32;
var phi_3739_: i32;
var phi_2260_: bool;
var phi_3747_: f32;
var phi_3769_: f32;
var local_11: f32;
var local_12: f32;
var phi_3773_: vec3<f32>;
var phi_3782_: vec3<f32>;
var phi_3878_: vec3<f32>;
var local_13: f32;
var local_14: f32;
var phi_3799_: vec3<f32>;
var phi_3806_: vec3<f32>;
var phi_3813_: vec3<f32>;
var phi_3877_: vec3<f32>;
var phi_3888_: vec3<f32>;
var phi_3889_: vec3<f32>;
var phi_3887_: vec3<f32>;
var local_15: f32;
var phi_4009_: vec3<f32>;
var phi_4008_: vec3<f32>;
var phi_3876_: vec3<f32>;
var phi_3875_: vec3<f32>;
var phi_3901_: f32;
var phi_3906_: vec3<f32>;
var phi_3993_: vec3<f32>;
var phi_3994_: f32;
var phi_3992_: vec3<f32>;
var phi_4003_: f32;
var phi_4004_: f32;
var phi_4071_: vec3<f32>;
var local_16: vec3<f32>;
var local_17: vec3<f32>;
var local_18: f32;
var local_19: f32;
var local_20: f32;
var local_21: f32;
var local_22: f32;
var local_23: f32;
var local_24: f32;
var local_25: f32;
var local_26: f32;
var local_27: f32;
let _e355 = given.uVar;
let _e356 = (_e355 > 0.5f);
let _e357 = !(_e356);
let _e360 = given.uKind[4i];
fsSky = mix(vec3<f32>(1f, 1f, 1f), (((_e360 * _e360) * 1.25f) + vec3<f32>(0.04f, 0.04f, 0.04f)), vec3<f32>(0.8f, 0.8f, 0.8f));
if _e356 {
phi_3633_ = -0.14f;
} else {
let _e366 = FSDRAW[1u];
let _e370 = given.uOwn[2i];
let _e374 = FSWET;
phi_3633_ = ((-(_e366) - (0.12f * max(_e370, 0f))) + (0.55f * _e374));
}
let _e378 = phi_3633_;
if _e356 {
let _e380 = given.uTone;
let _e384 = given.uLoop;
phi_3634_ = ((0.02f + (0.06f * _e380)) + (0.015f * sin((_e384 * 6.2831855f))));
} else {
let _e390 = given.uTone;
let _e394 = given.uLoop;
phi_3634_ = ((0.015f + (0.07f * _e390)) + (0.02f * sin((_e394 * 6.2831855f))));
}
let _e400 = phi_3634_;
let _e403 = given.uOwn[0i];
let _e404 = (_e403 > 0f);
param_37 = (_e400 + (_e403 * select(0.62f, 0.24f, _e404)));
let _e408 = rot_f((&param_37));
gR1_ = _e408;
let _e411 = given.uLoop;
param_38 = ((select(0.035f, 0.03f, _e356) * cos((_e411 * 6.2831855f))) + (_e403 * select(-0.5f, 0.3f, _e404)));
let _e418 = rot_f((&param_38));
gR2_ = _e418;
let _e420 = given.uTone;
let _e421 = vec3(_e420);
let _e425 = given.uKind[3i];
let _e429 = given.uOwn[5i];
let _e431 = vec3(abs(_e429));
fsCore = mix(mix(vec3<f32>(1f, 0.5f, 0.2f), vec3<f32>(1f, 0.78f, 0.5f), _e421), (_e425 * 1.1f), _e431);
let _e433 = fsCore;
let _e435 = mix(mix(vec3<f32>(0.45f, 0.65f, 1f), vec3<f32>(1f, 0.75f, 0.55f), _e421), _e425, _e431);
let _e436 = FSWET;
let _e437 = (_e436 > 0f);
phi_1662_ = _e437;
if !(_e437) {
phi_1661_ = _e357;
if _e357 {
let _e439 = FSDAY;
let _e441 = FSSNOW;
phi_1661_ = ((_e439 > 0f) || (_e441 > 0f));
}
let _e445 = phi_1661_;
phi_1662_ = _e445;
}
let _e447 = phi_1662_;
let _e449 = given.uLevel;
let _e453 = given.uLow;
let _e455 = ((0.3f + (1.5f * _e449)) + (0.5f * _e453));
let _e456 = (*p_8);
pr = _e456;
if _e357 {
let _e458 = given.uTime;
let _e461 = given.uTravel;
let _e463 = ((_e458 * 0.07f) + (_e461 * 0.04f));
let _e464 = sin(_e463);
let _e470 = cos(_e463);
ro = vec3<f32>((_e464 * 3.3f), (1.3f + (0.5f * sin((_e463 * 0.43f)))), (_e470 * 3.3f));
let _e475 = given.uOwn[7i];
if (_e475 < 0f) {
let _e477 = ro;
ro = mix(_e477, vec3<f32>((_e464 * 0.5f), 3.6f, (_e470 * 0.5f)), vec3(-(_e475)));
}
if (_e475 > 0f) {
let _e485 = ro;
ro = mix(_e485, vec3<f32>((_e464 * 2.9f), (_e378 + 0.35f), (_e470 * 2.9f)), vec3(_e475));
}
let _e495 = ro;
fw = normalize((vec3<f32>(0f, (0.15f * max(_e475, 0f)), 0f) - _e495));
phi_3635_ = 1.45f;
} else {
let _e499 = given.uTravel;
let _e503 = given.uOwn[2i];
let _e505 = max(-(_e503), 0f);
let _e508 = given.uOwn[7i];
let _e513 = ((_e508 * select(1.15f, 0.95f, (_e508 > 0f))) - (0.28f * _e505));
ro = vec3<f32>((0.1f * sin((_e499 * 0.21000001f))), ((0.06f * sin(((_e499 * 0.27f) + 1f))) + (0.9f * _e505)), (_e499 * 0.3f));
let _e525 = given.uTime;
fw = normalize(vec3<f32>((0.3f * sin((_e525 * 0.06f))), (0.16f * sin(((_e525 * 0.045f) + 2f))), 1f));
if (_e513 != 0f) {
param_39 = _e513;
let _e536 = rot_f((&param_39));
let _e537 = fw;
let _e539 = (_e536 * _e537.yz);
fw[1u] = _e539.x;
fw[2u] = _e539.y;
}
param_40 = (0.15f * sin((_e525 * 0.04f)));
let _e547 = rot_f((&param_40));
let _e548 = (*p_8);
pr = (_e547 * _e548);
phi_3635_ = 0.62f;
}
let _e551 = phi_3635_;
let _e552 = fw;
let _e554 = normalize(cross(vec3<f32>(0f, 1f, 0f), _e552));
let _e558 = pr[0u];
let _e562 = pr[1u];
rd_1 = normalize((((_e552 * _e551) + (_e554 * _e558)) + (cross(_e552, _e554) * _e562)));
let _e566 = FSMOON;
phi_3715_ = vec3<f32>(0f, 0f, 0f);
if ((_e566 > 0f) && _e357) {
let _e569 = (*p_8);
param_41 = _e569;
let _e570 = fsDisc_f((&param_41));
phi_3715_ = _e570;
}
let _e572 = phi_3715_;
phi_4040_ = vec3<f32>(0f, 0f, 0f);
phi_3967_ = vec3<f32>(1f, 1f, 1f);
phi_3638_ = 0i;
loop {
let _e574 = phi_4040_;
let _e576 = phi_3967_;
let _e578 = phi_3638_;
let _e579 = FSWET;
phi_4071_ = _e574;
if (_e578 < select(1i, 2i, (_e579 > 0f))) {
phi_1881_ = _e447;
if _e447 {
let _e584 = rd_1[1u];
phi_1881_ = (_e584 < -0.001f);
}
let _e587 = phi_1881_;
if _e587 {
let _e589 = ro[1u];
let _e592 = rd_1[1u];
phi_3639_ = ((_e378 - _e589) / _e592);
} else {
phi_3639_ = 100000f;
}
let _e595 = phi_3639_;
if _e357 {
let _e596 = ro;
let _e597 = rd_1;
let _e598 = dot(_e596, _e597);
let _e605 = given.uOwn[2i];
let _e609 = ((((_e598 * _e598) - dot(_e596, _e596)) + 3.4f) + (0.5f * max(-(_e605), 0f)));
let _e611 = -(_e598);
let _e613 = sqrt(max(_e609, 0f));
let _e616 = (_e611 + _e613);
phi_3646_ = (_e609 >= 0f);
if (_e616 < 0f) {
phi_3646_ = false;
}
let _e619 = phi_3646_;
phi_3658_ = max((_e611 - _e613), 0f);
phi_3645_ = _e619;
phi_3643_ = _e616;
} else {
if (_e578 > 0i) {
phi_3642_ = 6f;
} else {
let _e621 = FSDAY;
phi_3642_ = (9f - (1.5f * _e621));
}
let _e625 = phi_3642_;
phi_3658_ = 0.01f;
phi_3645_ = true;
phi_3643_ = _e625;
}
let _e627 = phi_3658_;
let _e629 = phi_3645_;
let _e631 = phi_3643_;
let _e632 = min(_e631, _e595);
if !(_e629) {
phi_3654_ = 0i;
} else {
if (_e578 > 0i) {
phi_3653_ = 46i;
} else {
if _e356 {
let _e635 = FSDAY;
if (_e635 > 0f) {
let _e639 = given.uOwn[2i];
phi_3651_ = select(36i, 50i, (_e639 < 0f));
} else {
phi_3651_ = 72i;
}
let _e643 = phi_3651_;
phi_3652_ = _e643;
} else {
phi_3652_ = 64i;
}
let _e645 = phi_3652_;
phi_3653_ = _e645;
}
let _e647 = phi_3653_;
phi_3654_ = _e647;
}
let _e649 = phi_3654_;
phi_3677_ = 0f;
phi_3669_ = 0f;
phi_3656_ = _e627;
phi_3655_ = 0i;
loop {
let _e651 = phi_3677_;
let _e653 = phi_3669_;
let _e655 = phi_3656_;
let _e657 = phi_3655_;
local_21 = _e651;
local_23 = _e655;
local_15 = _e653;
phi_3694_ = false;
if ((_e657 < _e649) && _e357) {
let _e660 = ro;
let _e661 = rd_1;
let _e663 = (_e660 + (_e661 * _e655));
param_42 = _e663;
let _e664 = mapd_f((&param_42));
if (_e664 < (0.0015f * _e655)) {
phi_3694_ = true;
break;
}
if (_e655 > _e632) {
phi_3694_ = false;
break;
}
let _e668 = (_e664 * 0.92f);
let _e669 = dot(_e663, _e663);
local_18 = (_e651 + 1f);
local_19 = (_e653 + (_e668 * exp((_e669 * -5f))));
local_20 = (_e655 + _e668);
continue;
} else {
break;
}
continuing {
let _e1303 = local_18;
phi_3677_ = _e1303;
let _e1306 = local_19;
phi_3669_ = _e1306;
let _e1309 = local_20;
phi_3656_ = _e1309;
phi_3655_ = (_e657 + 1i);
}
}
let _e679 = phi_3694_;
let _e1314 = local_21;
phi_3690_ = _e1314;
let _e1319 = local_23;
phi_3686_ = _e1319;
phi_3685_ = 0i;
loop {
let _e681 = phi_3690_;
let _e683 = phi_3686_;
let _e685 = phi_3685_;
local_10 = _e683;
local_25 = _e683;
local_11 = _e681;
local_12 = _e681;
local_13 = _e681;
local_14 = _e681;
phi_3692_ = _e679;
if ((_e685 < _e649) && _e356) {
let _e688 = ro;
let _e689 = rd_1;
param_43 = (_e688 + (_e689 * _e683));
let _e692 = mapd_f((&param_43));
if (_e692 < (0.001f * (1f + (_e683 * 3f)))) {
phi_3692_ = true;
break;
}
if (_e683 > _e632) {
phi_3692_ = _e679;
break;
}
local_22 = (_e681 + 1f);
local_24 = (_e683 + (_e692 * 0.92f));
continue;
} else {
break;
}
continuing {
let _e1316 = local_22;
phi_3690_ = _e1316;
let _e1321 = local_24;
phi_3686_ = _e1321;
phi_3685_ = (_e685 + 1i);
}
}
let _e703 = phi_3692_;
let _e705 = local_10;
phi_3720_ = _e703;
if (_e703 && (_e705 > _e595)) {
phi_3720_ = false;
}
let _e709 = phi_3720_;
let _e711 = rd_1[2u];
let _e712 = clamp(_e711, 0f, 1f);
let _e713 = FSMOON;
phi_3721_ = _e572;
if ((_e713 > 0f) && _e356) {
let _e716 = fsSky;
let _e717 = FSMOON;
phi_2133_ = _e709;
if _e709 {
let _e726 = given.uOwn[2i];
phi_2133_ = (_e726 < 0f);
}
let _e729 = phi_2133_;
let _e738 = given.uHits;
phi_3721_ = ((((_e716 * _e717) * ((0.06f + (0.55f * pow(_e712, 5f))) + ((0.6f * smoothstep(0.955f, 0.962f, _e712)) * select(1f, 0f, _e729)))) * (0.75f + (0.5f * _e449))) * (1f + (0.9f * _e738)));
}
let _e743 = phi_3721_;
let _e744 = FSDAY;
phi_3825_ = _e743;
if (_e744 > 0f) {
let _e746 = rd_1;
param_44 = _e746;
let _e747 = fsAir_f((&param_44));
if _e356 {
phi_3722_ = (0.75f + (0.35f * smoothstep(0.6f, 1f, _e712)));
} else {
phi_3722_ = 1f;
}
let _e752 = phi_3722_;
let _e754 = FSDAY;
phi_3825_ = mix(_e743, (_e747 * _e752), vec3(_e754));
}
let _e758 = phi_3825_;
let _e759 = !(_e709);
let _e760 = (_e447 && _e759);
phi_2182_ = _e760;
if _e760 {
phi_2182_ = (_e595 < select(10000f, 9f, _e356));
}
let _e764 = phi_2182_;
let _e1333 = local_25;
phi_3727_ = _e1333;
if _e764 {
phi_3727_ = _e595;
}
let _e766 = phi_3727_;
let _e767 = ro;
let _e768 = rd_1;
let _e770 = (_e767 + (_e768 * _e766));
pos_3 = _e770;
n_2 = vec3<f32>(0f, 1f, 0f);
phi_3778_ = 0f;
if _e709 {
if _e356 {
phi_3736_ = (0.0012f * (1f + _e766));
} else {
phi_3736_ = 0.0025f;
}
let _e774 = phi_3736_;
param_45 = _e770;
param_46 = _e774;
let _e775 = normalAt_f((&param_45), (&param_46));
n_2 = _e775;
param_47 = _e770;
let _e776 = mapd_f((&param_47));
let _e777 = gTrap;
phi_3778_ = exp((-(_e777) * select(7f, 9f, _e356)));
}
let _e783 = phi_3778_;
let _e784 = FSDAY;
let _e785 = (_e784 > 0f);
phi_2232_ = _e785;
if _e785 {
phi_2232_ = (_e709 || _e764);
}
let _e788 = phi_2232_;
phi_3769_ = 0f;
if _e788 {
let _e789 = n_2;
let _e790 = FSSUN;
let _e792 = clamp(dot(_e789, _e790), 0f, 1f);
phi_3745_ = 1f;
phi_3743_ = 0.03f;
phi_3739_ = 0i;
loop {
let _e796 = phi_3745_;
let _e798 = phi_3743_;
let _e800 = phi_3739_;
phi_2260_ = _e356;
if _e356 {
let _e803 = given.uOwn[2i];
phi_2260_ = (_e803 >= 0f);
}
let _e806 = phi_2260_;
phi_3747_ = _e796;
if ((_e800 < select(7i, 3i, _e806)) && (_e792 > 0f)) {
let _e811 = FSSUN;
param_48 = ((_e770 + (_e789 * 0.012f)) + (_e811 * _e798));
let _e814 = mapd_f((&param_48));
let _e817 = min(_e796, ((14f * _e814) / _e798));
local_26 = _e817;
if (_e817 < 0.02f) {
phi_3747_ = _e817;
break;
}
local_27 = (_e798 + clamp(_e814, 0.03f, 0.4f));
continue;
} else {
break;
}
continuing {
let _e1339 = local_26;
phi_3745_ = _e1339;
let _e1342 = local_27;
phi_3743_ = _e1342;
phi_3739_ = (_e800 + 1i);
}
}
let _e823 = phi_3747_;
phi_3769_ = (_e792 * smoothstep(0f, 1f, clamp(_e823, 0f, 1f)));
}
let _e828 = phi_3769_;
phi_3878_ = vec3<f32>(0f, 0f, 0f);
if (_e709 && _e357) {
let _e831 = local_11;
let _e834 = local_12;
let _e836 = exp((_e834 * -0.03f));
let _e837 = n_2;
let _e838 = rd_1;
let _e844 = length(_e770);
let _e850 = clamp(dot(_e837, (-(_e770) / vec3(max(_e844, 0.0001f)))), 0f, 1f);
let _e851 = (_e844 - 0.2f);
let _e853 = given.uHits;
let _e863 = given.uCue;
let _e880 = FSMOON;
let _e882 = (((((_e850 * _e455) * 0.8f) / (0.15f + ((_e844 * _e844) * _e844))) * _e836) * (1f - _e880));
let _e898 = ((((mix(vec3<f32>(0.9f, 0.16f, 0.04f), _e433, vec3(clamp((_e882 * 0.7f), 0f, 1f))) * _e882) * 0.75f) + ((vec3<f32>(0.12f, 0.26f, 0.7f) * (0.006f + (0.05f * clamp(dot(_e837, vec3<f32>(-0.51847583f, 0.82956135f, 0.20739034f)), 0f, 1f)))) * _e836)) + ((vec3<f32>(0.2f, 0.4f, 1f) * pow((1f - clamp(dot(_e837, -(_e838)), 0f, 1f)), 3f)) * 0.05f));
let _e899 = FSOTHER;
phi_3773_ = _e898;
if _e899 {
let _e900 = n_2;
param_49 = _e898;
param_50 = _e770;
param_51 = _e900;
param_52 = _e836;
param_53 = _e828;
param_54 = clamp(dot(_e900, vec3<f32>(-0.7444375f, 0.4466625f, 0.49629167f)), 0f, 1f);
param_55 = (_e882 * 0.8f);
param_56 = mix(vec3<f32>(1f, 1f, 1f), _e433, vec3<f32>(0.6f, 0.6f, 0.6f));
let _e905 = fsStuff_f((&param_49), (&param_50), (&param_51), (&param_52), (&param_53), (&param_54), (&param_55), (&param_56));
phi_3773_ = _e905;
}
let _e907 = phi_3773_;
let _e908 = FSBARE;
phi_3782_ = _e907;
if (_e908 < 1f) {
param_57 = _e770;
let _e910 = n_2;
param_58 = _e910;
param_59 = 13.5f;
let _e911 = windows_f((&param_57), (&param_58), (&param_59));
phi_3782_ = (_e907 + ((_e911 * _e836) * 0.8f));
}
let _e916 = phi_3782_;
let _e919 = given.uHigh;
phi_3878_ = ((_e916 + (((_e433 * _e783) * (0.03f + (0.25f * _e919))) * _e836)) + (((_e433 + vec3<f32>(0.4f, 0.3f, 0.3f)) * ((exp(-(pow(((_e851 - ((1f - _e853) * 1.7f)) * 5f), 2f))) * _e853) + (exp(-(pow(((_e851 - ((1f - _e863) * 1.9f)) * 3.5f), 2f))) * _e863))) * ((0.04f + (1.6f * _e783)) + (0.7f * _e850))));
}
let _e934 = phi_3878_;
phi_3877_ = _e934;
if (_e709 && _e356) {
let _e937 = local_13;
let _e940 = local_14;
let _e942 = exp((_e940 * -0.035f));
let _e943 = n_2;
let _e944 = rd_1;
let _e949 = pow((1f - clamp(dot(_e943, -(_e944)), 0f, 1f)), 3f);
let _e950 = (_e766 - 0.3f);
let _e952 = given.uHits;
let _e962 = given.uCue;
let _e973 = n_2[1u];
let _e974 = clamp(_e973, 0f, 1f);
let _e977 = n_2[2u];
let _e979 = clamp(-(_e977), 0f, 1f);
let _e981 = (_e974 + _e979);
let _e984 = pos_3[2u];
let _e987 = pos_3[1u];
let _e993 = vec3((0.5f + (0.5f * sin(((_e984 * 0.8f) + (_e987 * 2f))))));
let _e994 = mix(vec3<f32>(0.12f, 0.3f, 0.75f), vec3<f32>(0.5f, 0.35f, 0.95f), _e993);
let _e995 = FSBARE;
phi_3799_ = _e994;
if (_e995 > 0f) {
let _e999 = given.uKind[0i];
let _e1002 = given.uKind[1i];
let _e1004 = FSBARE;
phi_3799_ = mix(_e994, mix(_e999, _e1002, _e993), vec3(_e1004));
}
let _e1008 = phi_3799_;
let _e1009 = rd_1;
let _e1010 = n_2;
let _e1014 = pow(clamp(dot(reflect(_e1009, _e1010), vec3<f32>(0f, 0.24253562f, 0.9701425f)), 0f, 1f), 6f);
let _e1033 = (((((_e1008 * (0.004f + (_e981 * 0.02f))) * _e942) * (0.35f + _e449)) + ((((_e1008 * _e949) * 0.04f) * _e942) * (0.4f + _e449))) + ((((mix(_e435, _e1008, vec3<f32>(0.5f, 0.5f, 0.5f)) * _e1014) * 0.16f) * _e942) * (0.3f + _e449)));
let _e1034 = FSOTHER;
phi_3806_ = _e1033;
if _e1034 {
let _e1035 = n_2;
let _e1042 = FSDAY;
param_60 = _e1033;
param_61 = _e770;
param_62 = _e1035;
param_63 = _e942;
param_64 = _e828;
param_65 = (0.35f + (0.65f * clamp(dot(_e1035, vec3<f32>(-0.6092077f, 0.6092077f, -0.5076731f)), 0f, 1f)));
param_66 = (((_e1014 * 0.5f) * _e942) * (1f - _e1042));
param_67 = _e435;
let _e1045 = fsStuff_f((&param_60), (&param_61), (&param_62), (&param_63), (&param_64), (&param_65), (&param_66), (&param_67));
phi_3806_ = _e1045;
}
let _e1047 = phi_3806_;
let _e1048 = FSBARE;
phi_3813_ = _e1047;
if (_e1048 < 1f) {
param_68 = _e770;
let _e1050 = n_2;
param_69 = _e1050;
param_70 = 27f;
let _e1051 = windows_f((&param_68), (&param_69), (&param_70));
let _e1058 = given.uOwn[2i];
phi_3813_ = (_e1047 + (((_e1051 * _e942) * 1.5f) / vec3((1f + (((_e766 * _e766) * 0.5f) * (1f - (0.85f * max(-(_e1058), 0f))))))));
}
let _e1069 = phi_3813_;
let _e1072 = given.uHigh;
let _e1078 = FSBARE;
let _e1089 = given.uOwn[2i];
phi_3877_ = ((_e1069 + (((_e1008 * _e783) * (0.05f + (0.4f * _e1072))) * _e942)) + (((mix(vec3<f32>(0.75f, 0.85f, 1f), _e360, vec3(_e1078)) * ((exp(-(pow(((_e950 - ((1f - _e952) * 5f)) * 3.5f), 2f))) * _e952) + (exp(-(pow(((_e950 - ((1f - _e962) * 7f)) * 2.5f), 2f))) * _e962))) * ((0.02f + (0.8f * _e783)) + (0.2f * _e949))) * (1f + (3f * max(-(_e1089), 0f)))));
}
let _e1097 = phi_3877_;
phi_4008_ = vec3<f32>(0f, 0f, 0f);
phi_3876_ = _e1097;
if _e357 {
phi_3888_ = _e1097;
if _e759 {
phi_3888_ = _e758;
}
let _e1099 = phi_3888_;
let _e1100 = FSDAY;
let _e1102 = FSWET;
let _e1105 = FSSNOW;
phi_3887_ = _e1099;
if (((_e1100 > 0f) || (_e1102 > 0f)) || (_e1105 > 0f)) {
phi_3889_ = _e1099;
if _e764 {
param_71 = _e770;
param_72 = _e758;
param_73 = _e455;
param_74 = (_e828 * 1.4705882f);
let _e1109 = fsGround_f((&param_71), (&param_72), (&param_73), (&param_74));
let _e1110 = FSDAY;
let _e1111 = FSWET;
let _e1112 = FSSNOW;
phi_3889_ = mix(_e758, _e1109, vec3(max(_e1110, max(_e1111, _e1112))));
}
let _e1118 = phi_3889_;
phi_3887_ = _e1118;
}
let _e1120 = phi_3887_;
let _e1121 = FSMOON;
phi_4009_ = vec3<f32>(0f, 0f, 0f);
if (_e1121 < 1f) {
let _e1124 = local_15;
let _e1128 = FSMOON;
let _e1131 = FSDAY;
phi_4009_ = (((((_e433 * _e1124) * _e455) * 1.6f) * (1f - _e1128)) * (1f - (0.8f * _e1131)));
}
let _e1136 = phi_4009_;
phi_4008_ = _e1136;
phi_3876_ = _e1120;
}
let _e1138 = phi_4008_;
let _e1140 = phi_3876_;
phi_3994_ = 1f;
phi_3992_ = _e1140;
if _e356 {
let _e1142 = FSDAY;
let _e1146 = exp((-(_e766) * (0.36f - (0.12f * _e1142))));
phi_3875_ = _e1140;
if _e764 {
let _e1149 = given.uKind[0i];
let _e1151 = FSDAY;
phi_3875_ = ((_e1149 * _e1149) * (0.02f + (0.3f * _e1151)));
}
let _e1156 = phi_3875_;
let _e1157 = (_e1156 * _e1146);
let _e1158 = FSMOON;
let _e1160 = FSDAY;
phi_3906_ = _e1157;
if ((_e1158 > 0f) || (_e1160 > 0f)) {
if (_e709 || _e764) {
phi_3901_ = (1f - _e1146);
} else {
phi_3901_ = 1f;
}
let _e1166 = phi_3901_;
phi_3906_ = (_e1157 + (_e758 * _e1166));
}
let _e1170 = phi_3906_;
let _e1171 = FSDAY;
phi_3993_ = _e1170;
if (_e1171 < 1f) {
let _e1185 = FSDAY;
phi_3993_ = (_e1170 + ((((_e435 * (0.3f + _e449)) * (1f - exp((_e766 * -0.3f)))) * ((pow(_e712, 1500f) * 2f) + (pow(_e712, 80f) * 0.14f))) * (1f - _e1185)));
}
let _e1190 = phi_3993_;
phi_3994_ = _e1146;
phi_3992_ = _e1190;
}
let _e1192 = phi_3994_;
let _e1194 = phi_3992_;
let _e1195 = FSWET;
if (_e1195 == 0f) {
phi_4071_ = (_e1194 + _e1138);
break;
}
let _e1199 = (_e764 && (_e578 == 0i));
if _e1199 {
let _e1200 = FSWET;
if _e356 {
phi_4003_ = (0.5f * _e1192);
} else {
phi_4003_ = 1f;
}
let _e1203 = phi_4003_;
phi_4004_ = (1f - (_e1200 * _e1203));
} else {
phi_4004_ = 1f;
}
let _e1207 = phi_4004_;
let _e1211 = (_e574 + (_e576 * ((_e1194 * _e1207) + _e1138)));
local_16 = _e1211;
if !(_e1199) {
phi_4071_ = _e1211;
break;
}
let _e1214 = rd_1[1u];
let _e1221 = FSWET;
let _e1226 = given.uKind[0i];
let _e1232 = pos_3[0u];
let _e1235 = pos_3[2u];
let _e1238 = given.uTime;
let _e1247 = pos_3[2u];
let _e1249 = pos_3[0u];
ro = (_e770 + vec3<f32>(0f, 0.004f, 0f));
let _e1262 = rd_1[1u];
rd_1[1u] = -(_e1262);
let _e1265 = rd_1;
let _e1267 = (_e1265.xz + ((vec2<f32>(sin((((_e1232 * 23f) + (3f * sin(((_e1235 * 11f) + (_e1238 * 0.5f))))) - (_e1238 * 0.7f))), sin((((_e1247 * 27f) + (3f * sin(((_e1249 * 9f) - (_e1238 * 0.4f))))) + (_e1238 * 0.6f)))) * 0.3f) * 0.05f));
rd_1[0u] = _e1267.x;
rd_1[2u] = _e1267.y;
let _e1271 = rd_1;
rd_1 = normalize(_e1271);
local_17 = (_e576 * (mix(vec3<f32>(0.85f, 0.85f, 0.85f), mix(_e1226, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.5f, 0.5f, 0.5f)), vec3<f32>(0.5f, 0.5f, 0.5f)) * ((_e1221 * (0.5f + (0.5f * pow((1f - clamp(-(_e1214), 0f, 1f)), 2f)))) * _e1192)));
continue;
} else {
break;
}
continuing {
let _e1285 = local_16;
phi_4040_ = _e1285;
let _e1288 = local_17;
phi_3967_ = _e1288;
phi_3638_ = (_e578 + 1i);
}
}
let _e1275 = phi_4071_;
param_75 = _e1275;
let _e1276 = screenOf_f((&param_75));
return _e1276;
}
fn worldStand_f(p_9: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_76: f32;
var phi_4104_: f32;
let _e312 = given.uStand[0u];
param_76 = _e312;
let _e313 = rot_f((&param_76));
let _e314 = (*p_9);
(*p_9) = (_e313 * _e314);
let _e318 = given.uBend[0u];
if (_e318 > 1.5f) {
let _e320 = (6.2831855f / _e318);
let _e321 = (*p_9);
let _e322 = length(_e321);
if (_e322 > 0.00001f) {
let _e325 = (*p_9)[1u];
let _e327 = (*p_9)[0u];
phi_4104_ = atan2(_e325, _e327);
} else {
phi_4104_ = 0f;
}
let _e330 = phi_4104_;
let _e337 = abs(((_e330 - (floor((_e330 / _e320)) * _e320)) - (3.1415927f / _e318)));
(*p_9) = (vec2<f32>(cos(_e337), sin(_e337)) * _e322);
}
let _e344 = given.uBend[1u];
let _e346 = (*p_9);
let _e347 = (*p_9);
let _e352 = (*p_9);
(*p_9) = (_e352 * max(0.2f, (1f + ((0.55f * _e344) * dot(_e346, _e347)))));
let _e356 = given.uBend[2u];
let _e359 = (*p_9)[1u];
let _e362 = given.uTime;
let _e366 = (*p_9)[1u];
let _e374 = (*p_9)[0u];
let _e379 = (*p_9)[0u];
let _e388 = (*p_9);
(*p_9) = (_e388 + (vec2<f32>((sin(((_e359 * 9f) + (_e362 * 0.53f))) + (0.6f * sin(((_e366 * 21f) - (_e362 * 0.71f))))), (sin(((_e374 * 8f) - (_e362 * 0.47f))) + (0.6f * sin(((_e379 * 19f) + (_e362 * 0.67f)))))) * (0.02f * _e356)));
let _e390 = (*p_9);
let _e393 = given.uStand[3u];
let _e397 = given.uStand;
return ((_e390 / vec2(_e393)) + _e397.yz);
}
fn main_1() {
var param_77: vec2<f32>;
var param_78: vec2<f32>;
var param_79: vec3<f32>;
var param_80: vec2<f32>;
var param_81: vec3<f32>;
var param_82: f32;
var param_83: vec3<f32>;
var param_84: vec2<f32>;
var phi_3589_: f32;
var phi_3590_: f32;
var phi_3591_: f32;
var phi_3592_: vec2<f32>;
var phi_3593_: vec3<f32>;
let _e318 = given.uOwn[1i];
FSFOLDS = (4f + (_e318 * select(2f, -1.6f, (_e318 > 0f))));
let _e323 = FSFOLDS;
let _e324 = FSFOLDS;
FSLAST = ((_e323 - ceil(_e324)) + 1f);
let _e328 = FSFOLDS;
FSDEEP = i32(ceil(_e328));
FSROUND = (0.9f * max(_e318, 0f));
let _e335 = given.uOwn[6i];
FSBIG = (3f + (_e335 * select(0.5f, 0.8f, (_e335 > 0f))));
let _e342 = given.uOwn[2i];
let _e343 = (_e342 > 0f);
if _e343 {
phi_3589_ = (1.74f - (0.62f * _e342));
} else {
phi_3589_ = 9f;
}
let _e347 = phi_3589_;
FSBALL = _e347;
if _e343 {
phi_3590_ = (0.86f * _e342);
} else {
phi_3590_ = -9f;
}
let _e350 = phi_3590_;
FSBORE = _e350;
if (_e342 < 0f) {
phi_3591_ = (2f + (2.12f * _e342));
} else {
phi_3591_ = 99f;
}
let _e355 = phi_3591_;
FSROOF = _e355;
let _e358 = given.uOwn[3i];
FSDAY = max(_e358, 0f);
FSMOON = max(-(_e358), 0f);
let _e364 = given.uOwn[4i];
FSWET = max(_e364, 0f);
FSSNOW = max(-(_e364), 0f);
let _e370 = given.uOwn[5i];
FSBARE = max(-(_e370), 0f);
FSLIT = max(_e370, 0f);
FSDRAW = (vec3<f32>(1f, 1f, 1f) + (vec3<f32>(-0.44f, 0.32f, -0.44f) * max(-(_e342), 0f)));
let _e378 = FSBARE;
let _e380 = FSDAY;
let _e383 = FSSNOW;
FSOTHER = (((_e378 > 0f) || (_e380 > 0f)) || (_e383 > 0f));
FSSUN = vec3<f32>(-0.57f, 0.68f, 0.46f);
let _e387 = gl_FragCoord_1[0u];
let _e390 = given.uRes[1u];
let _e392 = gl_FragCoord_1[1u];
let _e394 = gl_FragCoord_1;
let _e399 = vec4<f32>(_e387, (_e390 - _e392), _e394.z, _e394.w).xy;
let _e401 = given.uRes;
let _e405 = ((_e399 - (_e401 * 0.5f)) / vec2(_e390));
let _e407 = given.uSize;
let _e410 = (_e405 / vec2((0.5f + _e407)));
let _e412 = given.uWorld;
let _e413 = (_e412 > 0.5f);
phi_3592_ = _e410;
if _e413 {
param_77 = _e410;
let _e414 = worldStand_f((&param_77));
phi_3592_ = _e414;
}
let _e416 = phi_3592_;
param_78 = _e416;
let _e417 = render_f((&param_78));
let _e418 = max(_e417, vec3<f32>(0f, 0f, 0f));
phi_3593_ = _e418;
if _e413 {
param_79 = _e418;
param_80 = _e405;
let _e419 = worldColour_f((&param_79), (&param_80));
phi_3593_ = _e419;
}
let _e421 = phi_3593_;
param_81 = _e421;
let _e423 = given.uHue;
param_82 = _e423;
let _e424 = hueShift_f((&param_81), (&param_82));
param_83 = _e424;
let _e425 = grade_f((&param_83));
let _e427 = given.uTime;
param_84 = (_e399 + vec2((fract(_e427) * 91.7f)));
let _e432 = hash21_f((&param_84));
let _e437 = clamp((_e425 + vec3(((_e432 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e437.x, _e437.y, _e437.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
