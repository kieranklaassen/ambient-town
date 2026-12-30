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
var<private> SLANT: f32;
var<private> CA: f32;
var<private> SA: f32;
@group(0) @binding(1)
var uMapT: texture_2d<f32>;
@group(0) @binding(2)
var uMapS: sampler;
var<private> SEEDS: f32;
@group(0) @binding(0)
var<storage> given: U;
var<private> sfLeaf: vec3<f32>;
var<private> sfWall: f32;
var<private> gl_FragCoord_1: vec4<f32>;
var<private> fragColor: vec4<f32>;
fn hash21_f(p: ptr<function, vec2<f32>>) -> f32 {
let _e284 = (*p);
(*p) = fract((_e284 * vec2<f32>(105.354f, 406.228f)));
let _e287 = (*p);
let _e288 = (*p);
let _e291 = (*p);
(*p) = (_e291 + vec2(dot(_e287, (_e288 + vec2<f32>(47.04f, 47.04f)))));
let _e295 = (*p)[0u];
let _e297 = (*p)[1u];
return fract((_e295 * _e297));
}
fn gradeToRgb_f(c: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e284 = (*c);
let _e292 = (*c)[2u];
let _e296 = (*c)[1u];
return (mix(vec3<f32>(1f, 1f, 1f), clamp((abs(((fract((_e284.xxx + vec3<f32>(1f, 0.6666667f, 0.33333334f))) * 6f) - vec3<f32>(3f, 3f, 3f))) - vec3<f32>(1f, 1f, 1f)), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f)), vec3(_e296)) * _e292);
}
fn gradeToHsv_f(c_1: ptr<function, vec3<f32>>) -> vec3<f32> {
var q: vec4<f32>;
var r: vec4<f32>;
let _e286 = (*c_1);
let _e291 = (*c_1);
let _e297 = (*c_1)[2u];
let _e299 = (*c_1)[1u];
let _e302 = mix(vec4<f32>(_e286.z, _e286.y, -1f, 0.6666667f), vec4<f32>(_e291.y, _e291.z, 0f, -0.33333334f), vec4(step(_e297, _e299)));
q = _e302;
let _e305 = (*c_1)[0u];
let _e310 = (*c_1)[0u];
let _e315 = q[0u];
let _e316 = (*c_1)[0u];
r = mix(vec4<f32>(_e302.x, _e302.y, _e302.w, _e305), vec4<f32>(_e310, _e302.y, _e302.z, _e302.x), vec4(step(_e315, _e316)));
let _e321 = r[0u];
let _e323 = r[3u];
let _e325 = r[1u];
let _e327 = (_e321 - min(_e323, _e325));
let _e329 = r[2u];
let _e330 = r[3u];
let _e331 = r[1u];
let _e338 = r[0u];
let _e341 = r[0u];
return vec3<f32>(abs((_e329 + ((_e330 - _e331) / ((6f * _e327) + 0.000001f)))), (_e327 / (_e338 + 0.000001f)), _e341);
}
fn grade_f(c_2: ptr<function, vec3<f32>>) -> vec3<f32> {
var h: vec3<f32>;
var param: vec3<f32>;
var param_1: vec3<f32>;
var phi_4003_: bool;
let _e288 = given.uCalm;
let _e289 = (_e288 <= 0f);
phi_4003_ = _e289;
if _e289 {
let _e291 = given.uPull;
phi_4003_ = (_e291 <= 0f);
}
let _e294 = phi_4003_;
if _e294 {
let _e295 = (*c_2);
return _e295;
}
let _e296 = (*c_2);
param = _e296;
let _e297 = gradeToHsv_f((&param));
h = _e297;
let _e299 = given.uArcMid;
let _e301 = given.uArcWide;
let _e303 = h[0u];
let _e311 = h[1u];
let _e314 = h[2u];
param_1 = vec3<f32>(fract((_e299 + (_e301 * sin((6.2831855f * (_e303 - 0.32f)))))), (_e311 * 0.9f), _e314);
let _e316 = gradeToRgb_f((&param_1));
let _e317 = (*c_2);
let _e319 = given.uPull;
(*c_2) = mix(_e317, _e316, vec3(_e319));
let _e322 = (*c_2);
let _e324 = (*c_2);
(*c_2) = mix(_e324, vec3(dot(_e322, vec3<f32>(0.299f, 0.587f, 0.114f))), vec3(_e288));
let _e328 = min(_e288, 0.5f);
let _e329 = (*c_2);
return ((_e329 * (1f - (0.2f * _e328))) + vec3((0.024f * _e328)));
}
fn hueShift_f(c_3: ptr<function, vec3<f32>>, turn: ptr<function, f32>) -> vec3<f32> {
let _e285 = (*turn);
let _e286 = (_e285 * 6.2831855f);
let _e287 = cos(_e286);
let _e288 = (*c_3);
let _e290 = (*c_3);
let _e295 = (*c_3);
return (((_e288 * _e287) + (cross(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e290) * sin(_e286))) + ((vec3<f32>(0.57735f, 0.57735f, 0.57735f) * dot(vec3<f32>(0.57735f, 0.57735f, 0.57735f), _e295)) * (1f - _e287)));
}
fn worldLight_f(c_4: ptr<function, vec3<f32>>) -> f32 {
let _e284 = (*c_4);
return dot(_e284, vec3<f32>(0.299f, 0.587f, 0.114f));
}
fn worldColour_f(c_5: ptr<function, vec3<f32>>, p_1: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_2: vec3<f32>;
var param_3: vec3<f32>;
var param_4: vec3<f32>;
var phi_4379_: f32;
var phi_4380_: vec3<f32>;
var phi_4381_: f32;
let _e288 = (*c_5);
let _e292 = given.uTouch[0u];
(*c_5) = (min(_e288, vec3<f32>(4f, 4f, 4f)) * exp2((1.5f * _e292)));
let _e296 = (*c_5);
let _e299 = given.uTouch[1u];
(*c_5) = max(mix(vec3<f32>(0.42f, 0.42f, 0.42f), _e296, vec3((1f + (select(1.1f, 0.7f, (_e299 < 0f)) * _e299)))), vec3<f32>(0f, 0f, 0f));
let _e307 = (*c_5);
param_2 = _e307;
let _e308 = worldLight_f((&param_2));
let _e311 = given.uTouch[3u];
phi_4379_ = _e308;
if (_e311 > 0f) {
let _e313 = (*c_5);
(*c_5) = max((_e313 + vec3((_e311 * (1f - (2f * min(_e308, 1f)))))), vec3<f32>(0f, 0f, 0f));
let _e321 = (*c_5);
param_3 = _e321;
let _e322 = worldLight_f((&param_3));
phi_4379_ = _e322;
}
let _e324 = phi_4379_;
let _e326 = given.uToned;
if (_e326 > 0f) {
let _e328 = clamp(_e324, 0f, 1f);
if (_e328 < 0.5f) {
let _e332 = given.uTones[0i];
let _e335 = given.uTones[1i];
phi_4380_ = mix(_e332, _e335, vec3(smoothstep(0f, 0.5f, _e328)));
} else {
let _e341 = given.uTones[1i];
let _e344 = given.uTones[2i];
phi_4380_ = mix(_e341, _e344, vec3(smoothstep(0.5f, 1f, _e328)));
}
let _e349 = phi_4380_;
let _e350 = (*c_5);
(*c_5) = mix(_e350, _e349, vec3(_e326));
}
let _e353 = (*c_5);
param_4 = _e353;
let _e354 = worldLight_f((&param_4));
let _e356 = (*c_5);
let _e359 = given.uTouch[2u];
(*c_5) = max(mix(vec3(_e354), _e356, vec3((1f + (select(1.2f, 1f, (_e359 < 0f)) * _e359)))), vec3<f32>(0f, 0f, 0f));
let _e369 = given.uMist[3u];
if (_e369 > 0f) {
let _e372 = (*p_1)[1u];
let _e374 = clamp((0.5f + _e372), 0f, 1f);
let _e376 = given.uMistFrom;
if (_e376 < 0f) {
phi_4381_ = mix(1f, (1f - _e374), -(_e376));
} else {
phi_4381_ = mix(1f, _e374, _e376);
}
let _e383 = phi_4381_;
let _e384 = (*c_5);
let _e386 = given.uMist;
(*c_5) = mix(_e384, _e386.xyz, vec3(clamp((_e369 * mix(1f, (1.4f * _e383), abs(_e376))), 0f, 1f)));
}
let _e395 = (*c_5);
let _e397 = given.uEdge;
let _e398 = (*p_1);
return (_e395 * (1f - (_e397 * smoothstep(0.3f, 1.05f, length((_e398 * vec2<f32>(0.8f, 1.1f)))))));
}
fn noise_f(p_2: ptr<function, vec2<f32>>) -> f32 {
var f: vec2<f32>;
var param_5: vec2<f32>;
var param_6: vec2<f32>;
var param_7: vec2<f32>;
var param_8: vec2<f32>;
let _e289 = (*p_2);
let _e290 = floor(_e289);
let _e291 = (*p_2);
let _e292 = fract(_e291);
f = ((_e292 * _e292) * (vec2<f32>(3f, 3f) - (_e292 * 2f)));
param_5 = _e290;
let _e297 = hash21_f((&param_5));
param_6 = (_e290 + vec2<f32>(1f, 0f));
let _e299 = hash21_f((&param_6));
let _e301 = f[0u];
param_7 = (_e290 + vec2<f32>(0f, 1f));
let _e304 = hash21_f((&param_7));
param_8 = (_e290 + vec2<f32>(1f, 1f));
let _e306 = hash21_f((&param_8));
let _e307 = f[0u];
let _e310 = f[1u];
return mix(mix(_e297, _e299, _e301), mix(_e304, _e306, _e307), _e310);
}
fn sfPaper_f(p_3: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_9: vec2<f32>;
let _e285 = (*p_3);
let _e286 = (*p_3);
let _e291 = (*p_3);
param_9 = (_e291 * 190f);
let _e293 = noise_f((&param_9));
return ((vec3<f32>(1.46f, 1.4f, 1.3f) * (1f - (0.1f * dot(_e285, _e286)))) * (0.97f + (0.05f * _e293)));
}
fn hash11_f(n: ptr<function, f32>) -> f32 {
let _e284 = (*n);
return fract((sin((_e284 * 127.1f)) * 43758.547f));
}
fn hash31_f(p_4: ptr<function, vec3<f32>>) -> f32 {
let _e284 = (*p_4);
(*p_4) = fract((_e284 * 0.1031f));
let _e287 = (*p_4);
let _e288 = (*p_4);
let _e292 = (*p_4);
(*p_4) = (_e292 + vec3(dot(_e287, (_e288.zyx + vec3<f32>(31.32f, 31.32f, 31.32f)))));
let _e296 = (*p_4)[0u];
let _e298 = (*p_4)[1u];
let _e301 = (*p_4)[2u];
return fract(((_e296 + _e298) * _e301));
}
fn noise_ff(p_5: ptr<function, vec3<f32>>) -> f32 {
var f_1: vec3<f32>;
var param_10: vec3<f32>;
var param_11: vec3<f32>;
var param_12: vec3<f32>;
var param_13: vec3<f32>;
var param_14: vec3<f32>;
var param_15: vec3<f32>;
var param_16: vec3<f32>;
var param_17: vec3<f32>;
let _e293 = (*p_5);
let _e294 = floor(_e293);
let _e295 = (*p_5);
let _e296 = fract(_e295);
f_1 = ((_e296 * _e296) * (vec3<f32>(3f, 3f, 3f) - (_e296 * 2f)));
param_10 = _e294;
let _e301 = hash31_f((&param_10));
param_11 = (_e294 + vec3<f32>(1f, 0f, 0f));
let _e303 = hash31_f((&param_11));
let _e305 = f_1[0u];
param_12 = (_e294 + vec3<f32>(0f, 1f, 0f));
let _e308 = hash31_f((&param_12));
param_13 = (_e294 + vec3<f32>(1f, 1f, 0f));
let _e310 = hash31_f((&param_13));
let _e311 = f_1[0u];
let _e314 = f_1[1u];
param_14 = (_e294 + vec3<f32>(0f, 0f, 1f));
let _e317 = hash31_f((&param_14));
param_15 = (_e294 + vec3<f32>(1f, 0f, 1f));
let _e319 = hash31_f((&param_15));
let _e320 = f_1[0u];
param_16 = (_e294 + vec3<f32>(0f, 1f, 1f));
let _e323 = hash31_f((&param_16));
param_17 = (_e294 + vec3<f32>(1f, 1f, 1f));
let _e325 = hash31_f((&param_17));
let _e326 = f_1[0u];
let _e328 = f_1[1u];
let _e331 = f_1[2u];
return mix(mix(mix(_e301, _e303, _e305), mix(_e308, _e310, _e311), _e314), mix(mix(_e317, _e319, _e320), mix(_e323, _e325, _e326), _e328), _e331);
}
fn sfHold_f(i: ptr<function, f32>, at: ptr<function, vec3<f32>>) -> f32 {
var param_18: vec3<f32>;
var param_19: f32;
let _e289 = given.uOwn[6i];
if (_e289 >= 0f) {
return 1f;
}
let _e291 = (*at);
param_18 = ((_e291 * 3.4f) + vec3<f32>(7f, 7f, 7f));
let _e294 = noise_ff((&param_18));
let _e296 = (*i);
param_19 = ((_e296 * 0.731f) + 3f);
let _e299 = hash11_f((&param_19));
return (1f - smoothstep(0f, 0.07f, ((((0.62f * _e294) + (0.38f * _e299)) - 1f) + (_e289 * -0.6f))));
}
fn piece_f(uv: ptr<function, vec2<f32>>) -> vec4<f32> {
var phi_366_: bool;
var phi_373_: bool;
var phi_380_: bool;
let _e285 = (*uv)[0u];
let _e286 = (_e285 < 0f);
phi_366_ = _e286;
if !(_e286) {
let _e288 = (*uv)[0u];
phi_366_ = (_e288 > 1f);
}
let _e291 = phi_366_;
phi_373_ = _e291;
if !(_e291) {
let _e294 = (*uv)[1u];
phi_373_ = (_e294 < 0f);
}
let _e297 = phi_373_;
phi_380_ = _e297;
if !(_e297) {
let _e300 = (*uv)[1u];
phi_380_ = (_e300 > 1f);
}
let _e303 = phi_380_;
if _e303 {
return vec4<f32>(0f, 0f, 0f, 0f);
}
let _e304 = (*uv);
let _e305 = textureSample(uMapT, uMapS, _e304);
return _e305;
}
fn seeds_f(p_6: ptr<function, vec3<f32>>, nw: ptr<function, vec3<f32>>, i_1: ptr<function, f32>, at_1: ptr<function, vec3<f32>>, N: ptr<function, f32>, gap: ptr<function, f32>, px: ptr<function, f32>, dim: ptr<function, f32>) -> vec4<f32> {
var m: vec4<f32>;
var param_20: vec2<f32>;
var param_21: vec2<f32>;
var param_22: vec2<f32>;
var param_23: f32;
var param_24: vec3<f32>;
var off: vec3<f32>;
var param_25: f32;
var q_1: vec2<f32>;
var param_26: f32;
var param_27: vec2<f32>;
var param_28: f32;
var phi_4214_: f32;
var phi_4218_: f32;
var phi_4222_: f32;
var phi_4215_: f32;
var phi_4219_: f32;
var phi_4225_: f32;
var phi_4226_: vec3<f32>;
var phi_4235_: vec3<f32>;
var phi_4227_: vec3<f32>;
var phi_4230_: vec3<f32>;
var phi_4232_: vec3<f32>;
var phi_4245_: vec3<f32>;
var phi_4247_: vec3<f32>;
var phi_4258_: vec3<f32>;
var phi_4259_: vec3<f32>;
var phi_4264_: vec3<f32>;
var phi_4306_: f32;
var phi_4297_: vec3<f32>;
var phi_4286_: vec3<f32>;
var phi_4294_: vec3<f32>;
var phi_4308_: f32;
var phi_4307_: vec3<f32>;
let _e303 = (*i_1);
let _e305 = (*N);
let _e307 = sqrt(((_e303 + 0.5f) / _e305));
let _e309 = (*at_1)[1u];
let _e311 = (*at_1)[0u];
let _e314 = fract((atan2(_e309, _e311) * 0.15915494f));
let _e315 = mix(0.03f, 0.97f, _e307);
param_20 = vec2<f32>(_e314, _e315);
let _e317 = piece_f((&param_20));
m = _e317;
let _e319 = min(_e314, (1f - _e314));
if (_e319 < 0.02f) {
param_21 = vec2<f32>(0.004f, _e315);
let _e322 = piece_f((&param_21));
param_22 = vec2<f32>(0.996f, _e315);
let _e324 = piece_f((&param_22));
let _e327 = m;
m = mix(((_e322 + _e324) * 0.5f), _e327, vec4(smoothstep(0f, 0.02f, _e319)));
}
let _e332 = m[3u];
let _e334 = given.uEnergy;
let _e338 = clamp((_e332 * (0.65f + (0.6f * _e334))), 0f, 1f);
let _e340 = given.uHits;
let _e342 = clamp((_e340 * 1.3f), 0f, 1f);
let _e344 = given.uCue;
let _e346 = (_e342 + (0.6f * _e344));
let _e354 = (_e346 * exp(-(pow(((_e307 - (1.15f * (1f - _e342))) * 8f), 2f))));
let _e357 = given.uTravel;
let _e362 = (0.5f + (0.5f * sin(((_e307 * 13f) - (_e357 * 1.7f)))));
let _e365 = given.uOwn[2i];
let _e369 = given.uOwn[3i];
let _e370 = abs(_e369);
let _e374 = given.uOwn[4i];
let _e375 = abs(_e374);
let _e378 = given.uOwn[6i];
let _e381 = max(max(abs(_e365), _e370), max(_e375, abs(_e378)));
let _e384 = given.uOwn[7i];
let _e385 = (_e384 != 0f);
phi_4218_ = 1f;
if _e385 {
if (_e384 > 0f) {
let _e387 = (*at_1)[1u];
let _e388 = (*at_1)[0u];
let _e394 = given.uTime;
phi_4214_ = (0.5f + (0.5f * sin((((5f * atan2(_e387, _e388)) + (15f * _e307)) - (_e394 * 0.21f)))));
} else {
let _e402 = given.uTime;
phi_4214_ = (0.5f + (0.5f * sin(((27f * _e307) - (_e402 * 0.27f)))));
}
let _e409 = phi_4214_;
phi_4218_ = mix(1f, (0.3f + (_e409 * sqrt(_e409))), abs(_e384));
}
let _e416 = phi_4218_;
let _e417 = (_e378 < 0f);
phi_4222_ = 1f;
if _e417 {
let _e418 = (*i_1);
param_23 = _e418;
let _e419 = (*at_1);
param_24 = _e419;
let _e420 = sfHold_f((&param_23), (&param_24));
phi_4222_ = _e420;
}
let _e422 = phi_4222_;
let _e423 = (*gap);
let _e427 = given.uLow;
let _e438 = (_e423 * (((0.13f + ((0.42f * pow(_e338, 0.6f)) * (0.88f + ((0.24f * _e427) * _e362)))) + ((0.03f * _e427) * _e362)) + (0.2f * _e354)));
let _e439 = (_e381 > 0f);
phi_4215_ = _e438;
if _e439 {
let _e440 = (*gap);
let _e449 = max(_e438, (((_e440 * 0.4f) * _e381) * ((0.85f + (0.15f * _e338)) + ((0.1f * _e362) * _e427))));
let _e450 = (*gap);
phi_4215_ = mix(_e449, min(_e449, (_e450 * 0.53f)), max(_e370, _e375));
}
let _e456 = phi_4215_;
phi_4219_ = _e456;
if _e385 {
let _e458 = (*gap);
phi_4219_ = min((_e456 * _e416), (_e458 * mix(0.62f, 0.51f, max(_e370, _e375))));
}
let _e464 = phi_4219_;
phi_4225_ = _e464;
if _e417 {
let _e465 = (*gap);
phi_4225_ = (mix(_e464, min(_e464, (_e465 * 0.42f)), min((_e378 * -4f), 1f)) * _e422);
}
let _e474 = phi_4225_;
let _e475 = (*p_6);
let _e476 = (*at_1);
let _e477 = (_e475 - _e476);
off = _e477;
let _e478 = length(_e477);
let _e479 = (*px);
let _e481 = (*px);
let _e483 = smoothstep((_e474 + _e479), (_e474 - _e481), _e478);
let _e484 = m[3u];
if (_e484 > 0.004f) {
let _e486 = m;
let _e488 = m[3u];
phi_4226_ = (pow((_e486.xyz / vec3(_e488)), vec3<f32>(1.4f, 1.4f, 1.4f)) * 1.2f);
} else {
phi_4226_ = vec3<f32>(0.5f, 0.42f, 0.3f);
}
let _e494 = phi_4226_;
phi_4235_ = vec3<f32>(0f, 0f, 0f);
phi_4227_ = _e494;
if _e439 {
let _e497 = given.uKind[1i];
let _e500 = given.uKind[0i];
let _e504 = (*i_1);
param_25 = (_e504 * 0.613f);
let _e506 = hash11_f((&param_25));
let _e512 = mix(_e497, _e500, vec3(clamp(((0.5f + (0.7f * (_e307 - 0.45f))) + (0.35f * (_e506 - 0.5f))), 0f, 1f)));
let _e516 = ((_e512 * (vec3<f32>(0.25f, 0.25f, 0.25f) + (_e512 * 0.75f))) * 1.15f);
let _e517 = m[3u];
phi_4235_ = _e516;
phi_4227_ = mix(_e494, _e516, vec3((_e381 * (1f - (0.75f * smoothstep(0f, 0.12f, _e517))))));
}
let _e525 = phi_4235_;
let _e527 = phi_4227_;
let _e530 = given.uKind[4i];
let _e534 = mix(_e527, (_e530 * 1.3f), vec3(clamp(_e354, 0f, 1f)));
let _e535 = max(_e474, 0.0001f);
let _e537 = clamp((_e478 / _e535), 0f, 1f);
let _e538 = (*nw);
let _e542 = clamp(((dot(_e538, vec3<f32>(-0.49629167f, 0.7444375f, -0.4466625f)) * 0.7f) + 0.3f), 0f, 1f);
let _e544 = vec2(_e535);
let _e559 = (_e534 * _e338);
let _e564 = (1f - (_e537 * _e537));
let _e573 = (0.5f * _e338);
let _e575 = (0.5f * _e354);
let _e580 = (_e534 * _e354);
let _e584 = (_e338 * _e338);
let _e586 = (_e354 * 0.5f);
let _e591 = -(max((_e478 - _e474), 0f));
let _e592 = (*gap);
let _e597 = (1f - _e483);
let _e599 = (((((((_e534 * (0.05f + (0.12f * _e542))) * (1f - ((0.6f * _e537) * _e537))) + (((_e559 * (0.5f + (1.3f * _e338))) * (0.45f + (0.55f * _e564))) * (0.3f + (0.7f * _e542)))) + (((vec3<f32>(1f, 0.95f, 0.85f) * pow(clamp((1f - (length(((_e477.xy / _e544) - vec2<f32>(-0.3f, 0.35f))) * 1.6f)), 0f, 1f), 3f)) * ((0.1f + _e573) + _e575)) * _e542)) + (_e580 * 0.8f)) * _e483) + (((_e534 * ((_e584 * 0.55f) + _e586)) * exp(((_e591 / _e592) * 5f))) * _e597));
if _e439 {
let _e600 = (*at_1);
let _e603 = max(length(_e600.xy), 0.0001f);
let _e604 = (*at_1)[1u];
let _e606 = (*at_1)[0u];
let _e609 = (vec3<f32>(-(_e604), _e606, 0f) / vec3(_e603));
let _e611 = given.uVar;
if (_e611 < 0.5f) {
let _e613 = (*at_1);
let _e618 = (*at_1)[2u];
let _e619 = ((_e613.xy / vec2(_e603)) * _e618);
phi_4230_ = vec3<f32>(_e619.x, _e619.y, -(_e603));
} else {
let _e624 = (*at_1);
let _e628 = SA;
let _e629 = ((_e624.xy / vec2(_e603)) * _e628);
let _e630 = CA;
phi_4230_ = vec3<f32>(_e629.x, _e629.y, -(_e630));
}
let _e636 = phi_4230_;
q_1 = (vec2<f32>(dot(_e477, _e609), dot(_e477, _e636)) / _e544);
let _e641 = max(_e374, 0f);
let _e643 = max(-(_e374), 0f);
let _e644 = max(_e369, 0f);
let _e646 = off[1u];
let _e647 = (_e646 / _e535);
let _e649 = off[0u];
let _e650 = (_e649 / _e535);
let _e655 = (_e647 * 0.8f);
let _e656 = (_e650 * 0.6f);
let _e664 = (clamp(((0.3f + (0.42f * _e542)) + ((0.34f * (_e655 - _e656)) * _e537)), 0f, 1f) * (0.55f + (0.45f * sqrt(max(_e564, 0f)))));
if (_e369 < 0f) {
let _e668 = given.uKind[2i];
phi_4232_ = (((_e668 * _e668) * (0.08f + (0.22f * _e542))) * -(_e369));
} else {
phi_4232_ = vec3<f32>(0f, 0f, 0f);
}
let _e676 = phi_4232_;
let _e680 = vec3(_e644);
let _e698 = (*gap);
let _e704 = (mix(mix(mix(_e676, (vec3<f32>(1.35f, 1.28f, 1.18f) * (0.45f + (0.55f * _e542))), _e680), (_e525 * (0.15f + (0.5f * _e542))), vec3(((_e644 * _e641) * 0.9f))), ((_e525 * (0.4f + (0.8f * _e542))) + vec3<f32>(0.1f, 0.1f, 0.1f)), vec3(((_e644 * _e643) * 0.55f))) * (1f - ((0.6f * _e422) * exp(((_e591 / _e698) * 5.5f)))));
let _e715 = (((_e534 * (0.1f + (1.05f * _e664))) * (0.75f + (0.35f * _e338))) + ((((_e534 * _e534) * _e338) * _e338) * 0.5f));
let _e716 = (_e643 > 0f);
phi_4245_ = _e715;
if _e716 {
let _e718 = q_1[0u];
let _e720 = (*i_1);
param_26 = _e720;
let _e721 = hash11_f((&param_26));
let _e728 = q_1[0u];
let _e731 = q_1[1u];
let _e734 = (*i_1);
param_27 = (vec2<f32>((_e728 * 9f), (_e731 * 2.5f)) + vec2(_e734));
let _e737 = noise_f((&param_27));
let _e738 = (*px);
phi_4245_ = mix(_e715, (((mix((_e534 * 0.22f), mix(_e534, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.35f, 0.35f, 0.35f)), vec3(((mix(smoothstep(0.35f, 0.75f, (0.5f + (0.5f * sin(((_e718 * 7.5f) + (1.5f * _e721)))))), 0.45f, clamp((((_e738 / _e474) * 5f) - 0.6f), 0f, 1f)) * (1f - (0.8f * max(-(_e365), 0f)))) * 0.8f))) * (0.15f + (0.95f * _e664))) * (0.85f + (0.25f * _e737))) * (0.75f + (0.6f * _e338))), vec3(_e643));
}
let _e766 = phi_4245_;
let _e767 = (_e641 > 0f);
phi_4247_ = _e766;
if _e767 {
let _e768 = vec2<f32>(_e650, _e647);
let _e769 = (_e768 - vec2<f32>(-0.36f, 0.42f));
let _e770 = dot(_e769, _e769);
let _e774 = (_e768 - vec2<f32>(0.35f, -0.42f));
let _e775 = dot(_e774, _e774);
let _e778 = exp((_e775 * -4f));
let _e813 = given.uHigh;
phi_4247_ = mix(_e766, (mix(((((_e534 * ((0.1f + (0.22f * _e542)) + _e573)) * (0.5f + ((0.5f * _e537) * _e537))) + (((_e534 * _e778) * (0.65f + (0.8f * _e338))) * (0.4f + (0.6f * _e542)))) + ((mix(_e534, vec3<f32>(1f, 1f, 1f), vec3<f32>(0.4f, 0.4f, 0.4f)) * 0.3f) * pow(_e537, 8f))), ((((_e534 * 0.95f) + vec3<f32>(0.02f, 0.02f, 0.02f)) * ((0.55f + (0.6f * _e778)) + _e573)) * (1f - (0.55f * pow(_e537, 7f)))), _e680) + ((vec3<f32>(1f, 0.97f, 0.92f) * exp((_e770 * -22f))) * (0.9f + (0.6f * _e813)))), vec3(_e641));
}
let _e821 = phi_4247_;
let _e823 = (_e821 + (_e580 * 0.7f));
let _e829 = (*gap);
let _e838 = (mix(_e704, _e823, vec3(_e483)) + ((((_e534 * ((_e584 * 0.25f) + _e586)) * exp(((_e591 / _e829) * 5f))) * _e597) * (1f - (0.8f * _e644))));
phi_4306_ = _e483;
phi_4297_ = _e838;
if (_e365 > 0f) {
let _e841 = sfLeaf[0u];
let _e843 = sfLeaf[1u];
let _e860 = (*nw);
let _e867 = clamp((0.5f + (0.5f * dot(normalize(((((_e609 * _e841) * 0.9f) + (_e636 * (0.35f - (0.5f * _e843)))) + (_e860 * 0.9f))), vec3<f32>(-0.49629167f, 0.7444375f, -0.4466625f)))), 0f, 1f);
let _e871 = abs(_e841);
let _e876 = mix(_e534, mix(_e534, vec3<f32>(1f, 0.96f, 0.9f), vec3<f32>(0.26f, 0.26f, 0.26f)), vec3(((smoothstep(0.55f, 1f, _e843) * 0.8f) + (0.12f * smoothstep(0.75f, 1f, _e871)))));
let _e898 = ((((((_e876 * (0.06f + (0.94f * smoothstep(0f, 0.85f, _e843)))) * (0.18f + ((0.95f * _e867) * _e867))) * (0.45f + (0.65f * _e542))) * ((0.85f + (0.12f * (0.5f + (0.5f * sin(((_e841 * 17f) + (_e843 * 3f))))))) + (0.12f * exp(((-(_e841) * _e841) * 60f))))) * (0.7f + (0.55f * _e338))) * (0.45f + (0.55f * _e416)));
phi_4258_ = _e898;
if _e716 {
phi_4258_ = mix(_e898, (_e898 * (0.55f + (0.75f * step(0.5f, fract(((_e841 * 2.5f) + 0.25f)))))), vec3(_e643));
}
let _e909 = phi_4258_;
phi_4259_ = _e909;
if _e767 {
phi_4259_ = mix(_e909, ((_e909 * 0.75f) + (_e876 * ((0.1f + (0.35f * pow(_e871, 4f))) + (0.3f * _e338)))), vec3(_e641));
}
let _e921 = phi_4259_;
let _e928 = smoothstep(0f, 0.4f, _e365);
let _e930 = sfLeaf[2u];
if (_e930 > 0.5f) {
phi_4264_ = (_e921 + ((_e876 * ((_e584 * 0.28f) + (_e354 * 0.55f))) * _e843));
} else {
phi_4264_ = ((_e704 * 0.5f) + ((_e534 * 0.12f) * _e542));
}
let _e937 = phi_4264_;
let _e940 = sfLeaf[2u];
phi_4306_ = mix(_e483, max(_e940, 0f), _e928);
phi_4297_ = mix(_e838, _e937, vec3(_e928));
}
let _e944 = phi_4306_;
let _e946 = phi_4297_;
phi_4308_ = _e944;
phi_4307_ = _e946;
if (_e365 < 0f) {
let _e948 = (*px);
let _e949 = (*gap);
let _e950 = (_e948 / _e949);
let _e952 = (0.2f * (2f - _e422));
let _e957 = sfWall;
let _e961 = sfWall;
let _e965 = (*gap);
let _e970 = clamp((0.35f + (((0.5f * (_e656 - _e655)) * (_e474 / _e965)) * 2.2f)), 0f, 1f);
let _e975 = sfWall;
let _e981 = (((mix(_e525, _e534, vec3<f32>(0.4f, 0.4f, 0.4f)) * (0.22f + (0.9f * _e542))) * (0.75f + (0.25f * smoothstep(0f, 0.15f, _e975)))) + (_e704 * 0.25f));
let _e995 = (((_e534 * (0.05f + ((0.35f * _e970) * _e542))) + ((_e559 * (0.35f + (0.9f * _e338))) * (0.4f + (0.6f * _e970)))) + ((_e981 * smoothstep((_e952 + 0.2f), _e952, _e961)) * 0.28f));
phi_4286_ = _e995;
if _e767 {
let _e998 = (vec2<f32>(_e650, _e647) - vec2<f32>(-0.4f, 0.5f));
let _e999 = dot(_e998, _e998);
phi_4286_ = (_e995 + (((_e534 * 0.25f) + (vec3<f32>(1f, 0.95f, 0.85f) * exp((_e999 * -14f)))) * _e641));
}
let _e1008 = phi_4286_;
phi_4294_ = _e1008;
if _e716 {
phi_4294_ = mix(_e1008, ((_e1008 * 0.25f) + ((_e823 * _e483) * 0.9f)), vec3(_e643));
}
let _e1016 = phi_4294_;
let _e1025 = smoothstep(0f, 0.4f, -(_e365));
phi_4308_ = mix(_e944, 1f, _e1025);
phi_4307_ = mix(_e946, mix(((_e1016 + (_e580 * 0.6f)) * (0.4f + (0.6f * _e416))), _e981, vec3((1f - smoothstep(((_e952 - 0.06f) - _e950), ((_e952 + 0.04f) + _e950), _e957)))), vec3(_e1025));
}
let _e1030 = phi_4308_;
let _e1032 = phi_4307_;
let _e1033 = (*i_1);
param_28 = (_e1033 * 0.517f);
let _e1035 = hash11_f((&param_28));
let _e1039 = ((_e346 * (0.16f + (0.1f * _e1035))) + _e575);
let _e1051 = (*dim);
let _e1052 = (*dim);
let _e1056 = (*dim);
let _e1060 = mix((_e599 * _e1056), (mix((_e1032 * (1f + _e1039)), mix(_e1032, (_e530 * (0.25f + (0.6f * _e542))), vec3((_e1030 * clamp((_e1039 * 1.3f), 0f, 1f)))), _e680) * mix(_e1051, sqrt(_e1052), 0.5f)), vec3(smoothstep(0f, 0.6f, _e381)));
return vec4<f32>(_e1060.x, _e1060.y, _e1060.z, _e1030);
}
let _e1065 = (*dim);
let _e1066 = (_e599 * _e1065);
return vec4<f32>(_e1066.x, _e1066.y, _e1066.z, _e483);
}
fn seedAt_f(i_2: ptr<function, f32>, cone: ptr<function, f32>) -> vec3<f32> {
let _e285 = (*i_2);
let _e288 = (6.2831855f * fract((_e285 * 0.618034f)));
let _e289 = (*cone);
if (_e289 < 0.5f) {
let _e291 = (*i_2);
let _e294 = SEEDS;
let _e296 = (1f - (((2f * _e291) + 1f) / _e294));
let _e299 = sqrt((1f - (_e296 * _e296)));
return vec3<f32>((cos(_e288) * _e299), (sin(_e288) * _e299), _e296);
}
let _e305 = SLANT;
let _e306 = (*i_2);
let _e308 = SEEDS;
let _e311 = (_e305 * sqrt(((_e306 + 0.5f) / _e308)));
let _e314 = SA;
let _e318 = SA;
let _e320 = CA;
return vec3<f32>(((cos(_e288) * _e311) * _e314), ((sin(_e288) * _e311) * _e318), (3f - (_e311 * _e320)));
}
fn sfNear_f(p_7: ptr<function, vec3<f32>>, phi: ptr<function, f32>, ic: ptr<function, f32>, q_2: ptr<function, f32>, last: ptr<function, f32>, cone_1: ptr<function, f32>, gap_1: ptr<function, f32>, i0_: ptr<function, f32>, at_2: ptr<function, vec3<f32>>) -> f32 {
var F: vec2<f32>;
var dphi: vec2<f32>;
var s3_: vec3<f32>;
var param_29: f32;
var param_30: f32;
var param_31: f32;
var param_32: f32;
var param_33: vec3<f32>;
var phi_4187_: f32;
var phi_4185_: f32;
var phi_4184_: f32;
var phi_4183_: i32;
var phi_4196_: f32;
var phi_4188_: vec3<f32>;
var phi_897_: bool;
var phi_926_: bool;
var phi_4210_: f32;
var phi_4205_: f32;
var phi_4207_: f32;
var phi_4201_: f32;
var phi_4195_: f32;
var local: f32;
var local_1: f32;
let _e300 = (*q_2);
let _e307 = pow(1.618034f, max(2f, floor((log((2.236068f * max(_e300, 1f))) * 1.0390435f))));
let _e309 = (*at_2);
let _e310 = (*p_7);
let _e316 = vec2<f32>(round((_e307 * 0.4472136f)), round((_e307 * 0.7236068f)));
F = _e316;
dphi = ((fract(((_e316 * 0.618034f) + vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.5f, 0.5f)) * 6.2831855f);
let _e323 = dphi[0u];
let _e325 = F[0u];
let _e327 = dphi[1u];
let _e329 = F[1u];
let _e334 = (*phi);
let _e335 = (*ic);
sfLeaf = vec3<f32>(0f, 0f, 0f);
sfWall = 0f;
let _e339 = (*i0_);
let _e342 = given.uOwn[2i];
let _e344 = max(_e342, 0f);
phi_4187_ = 1000000f;
phi_4185_ = _e339;
phi_4184_ = 1000f;
phi_4183_ = 0i;
loop {
let _e350 = phi_4187_;
let _e352 = phi_4185_;
let _e354 = phi_4184_;
let _e356 = phi_4183_;
local = _e354;
local_1 = _e352;
if (_e356 < 16i) {
let _e366 = dot(_e316, (floor((_naga_inverse_2x2_f32(mat2x2<f32>(vec2<f32>(_e323, _e325), vec2<f32>(_e327, _e329))) * vec2<f32>(_e334, _e335))) + (vec2<f32>(f32((_e356 & 3i)), f32((_e356 >> u32(2i)))) - vec2<f32>(1f, 1f))));
let _e368 = (*last);
if ((_e366 < 0f) || (_e366 > _e368)) {
phi_4207_ = _e350;
phi_4201_ = _e352;
phi_4195_ = _e354;
continue;
}
param_29 = _e366;
let _e371 = (*cone_1);
param_30 = _e371;
let _e372 = seedAt_f((&param_29), (&param_30));
s3_ = _e372;
let _e373 = (*p_7);
let _e374 = (_e373 - _e372);
let _e375 = length(_e374);
let _e376 = (*i0_);
phi_4196_ = _e354;
if (_e366 != _e376) {
phi_4196_ = min(_e354, _e375);
}
let _e380 = phi_4196_;
if (!((_e342 > 0f)) || (_e366 > _e350)) {
phi_4207_ = _e350;
phi_4201_ = _e352;
phi_4195_ = _e380;
continue;
}
let _e384 = _e372.xy;
let _e386 = max(length(_e384), 0.0001f);
let _e388 = s3_[1u];
let _e391 = s3_[0u];
let _e395 = (*cone_1);
if (_e395 < 0.5f) {
let _e400 = s3_[2u];
let _e401 = ((_e384 / vec2(_e386)) * _e400);
phi_4188_ = vec3<f32>(_e401.x, _e401.y, -(_e386));
} else {
let _e408 = SA;
let _e409 = ((_e384 / vec2(_e386)) * _e408);
let _e410 = CA;
phi_4188_ = vec3<f32>(_e409.x, _e409.y, -(_e410));
}
let _e416 = phi_4188_;
param_31 = ((_e366 * 0.37f) + 1f);
let _e419 = hash11_f((&param_31));
let _e421 = (*gap_1);
let _e425 = ((dot(_e374, (vec3<f32>(-(_e388), _e391, 0f) / vec3(_e386))) / _e421) + (0.16f * (_e419 - 0.5f)));
let _e427 = (*gap_1);
let _e434 = (((dot(_e374, _e416) / _e427) + 0.55f) / (((0.75f + (1.05f * _e344)) * (0.88f + (0.24f * _e419))) + 0.55f));
let _e437 = ((_e434 < 0f) || (_e434 > 1f));
phi_897_ = _e437;
if !(_e437) {
let _e439 = (*gap_1);
phi_897_ = (_e375 > (3.5f * _e439));
}
let _e443 = phi_897_;
if _e443 {
phi_4207_ = _e350;
phi_4201_ = _e352;
phi_4195_ = _e380;
continue;
}
let _e450 = ((((0.6f + (0.12f * _e344)) * sqrt((_e434 * 1.7f))) * pow((1f - _e434), 0.55f)) * 1.35f);
let _e452 = (abs(_e425) < _e450);
phi_926_ = _e452;
if _e452 {
param_32 = _e366;
param_33 = _e372;
let _e453 = sfHold_f((&param_32), (&param_33));
phi_926_ = (_e453 > 0.5f);
}
let _e456 = phi_926_;
phi_4210_ = _e350;
phi_4205_ = _e352;
if _e456 {
(*at_2) = _e372;
sfLeaf = vec3<f32>((_e425 / max(_e450, 0.001f)), _e434, 1f);
phi_4210_ = _e366;
phi_4205_ = _e366;
}
let _e461 = phi_4210_;
let _e463 = phi_4205_;
phi_4207_ = _e461;
phi_4201_ = _e463;
phi_4195_ = _e380;
continue;
} else {
break;
}
continuing {
let _e465 = phi_4207_;
let _e467 = phi_4201_;
let _e469 = phi_4195_;
phi_4187_ = _e465;
phi_4185_ = _e467;
phi_4184_ = _e469;
phi_4183_ = (_e356 + 1i);
}
}
let _e472 = local;
let _e475 = (*gap_1);
sfWall = (max((_e472 - length((_e309 - _e310))), 0f) / _e475);
let _e478 = local_1;
return _e478;
}
fn seedNear_f(p_8: ptr<function, vec3<f32>>, phi_1: ptr<function, f32>, ic_1: ptr<function, f32>, q_3: ptr<function, f32>, last_1: ptr<function, f32>, cone_2: ptr<function, f32>, at_3: ptr<function, vec3<f32>>) -> f32 {
var F_1: vec2<f32>;
var dphi_1: vec2<f32>;
var param_34: f32;
var param_35: f32;
var param_36: f32;
var param_37: f32;
var phi_4179_: f32;
var phi_4178_: f32;
var phi_4177_: i32;
var phi_4182_: f32;
var phi_4181_: f32;
var local_2: f32;
var local_3: f32;
var local_4: f32;
let _e296 = (*q_3);
let _e303 = pow(1.618034f, max(2f, floor((log((2.236068f * max(_e296, 1f))) * 1.0390435f))));
let _e308 = vec2<f32>(round((_e303 * 0.4472136f)), round((_e303 * 0.7236068f)));
F_1 = _e308;
dphi_1 = ((fract(((_e308 * 0.618034f) + vec2<f32>(0.5f, 0.5f))) - vec2<f32>(0.5f, 0.5f)) * 6.2831855f);
let _e315 = dphi_1[0u];
let _e317 = F_1[0u];
let _e319 = dphi_1[1u];
let _e321 = F_1[1u];
let _e326 = (*phi_1);
let _e327 = (*ic_1);
param_34 = 0f;
let _e331 = (*cone_2);
param_35 = _e331;
let _e332 = seedAt_f((&param_34), (&param_35));
(*at_3) = _e332;
phi_4179_ = 1000f;
phi_4178_ = 0f;
phi_4177_ = 0i;
loop {
let _e334 = phi_4179_;
let _e336 = phi_4178_;
let _e338 = phi_4177_;
local_2 = _e336;
if (_e338 < 4i) {
let _e348 = (*last_1);
let _e349 = clamp(dot(_e308, (floor((_naga_inverse_2x2_f32(mat2x2<f32>(vec2<f32>(_e315, _e317), vec2<f32>(_e319, _e321))) * vec2<f32>(_e326, _e327))) + vec2<f32>(f32((_e338 & 1i)), f32((_e338 >> u32(1i)))))), 0f, _e348);
param_36 = _e349;
let _e350 = (*cone_2);
param_37 = _e350;
let _e351 = seedAt_f((&param_36), (&param_37));
let _e352 = (*p_8);
let _e354 = (*p_8);
let _e356 = dot((_e351 - _e352), (_e351 - _e354));
phi_4182_ = _e334;
phi_4181_ = _e336;
if (_e356 < _e334) {
(*at_3) = _e351;
phi_4182_ = _e356;
phi_4181_ = _e349;
}
let _e359 = phi_4182_;
let _e361 = phi_4181_;
local_3 = _e359;
local_4 = _e361;
continue;
} else {
break;
}
continuing {
let _e367 = local_3;
phi_4179_ = _e367;
let _e370 = local_4;
phi_4178_ = _e370;
phi_4177_ = (_e338 + 1i);
}
}
let _e364 = local_2;
return _e364;
}
fn rot_f(a: ptr<function, f32>) -> mat2x2<f32> {
let _e284 = (*a);
let _e285 = cos(_e284);
let _e286 = (*a);
let _e287 = sin(_e286);
return mat2x2<f32>(vec2<f32>(_e285, -(_e287)), vec2<f32>(_e287, _e285));
}
fn screenOf_f(light: ptr<function, vec3<f32>>) -> vec3<f32> {
let _e284 = (*light);
(*light) = max(_e284, vec3<f32>(0f, 0f, 0f));
let _e286 = (*light);
let _e287 = (*light);
let _e291 = (*light);
(*light) = ((_e286 * (vec3<f32>(1f, 1f, 1f) + (_e287 * 0.18f))) / (vec3<f32>(1f, 1f, 1f) + _e291));
let _e294 = (*light);
return pow(_e294, vec3<f32>(0.4545f, 0.4545f, 0.4545f));
}
fn sfGround_f(p_9: ptr<function, vec2<f32>>) -> vec3<f32> {
var param_38: vec2<f32>;
var param_39: vec2<f32>;
var param_40: vec2<f32>;
var phi_4213_: vec3<f32>;
var phi_4212_: vec3<f32>;
let _e289 = given.uOwn[3i];
phi_4213_ = vec3<f32>(0f, 0f, 0f);
if (_e289 > 0f) {
let _e291 = (*p_9);
let _e293 = given.uVar;
let _e297 = (_e291 - vec2<f32>(0.07f, select(0f, -0.1f, (_e293 < 0.5f))));
let _e299 = (_e297 * vec2<f32>(1.6666666f, 2f));
let _e300 = dot(_e299, _e299);
let _e301 = (*p_9);
param_38 = _e301;
let _e302 = sfPaper_f((&param_38));
phi_4213_ = ((_e302 * (1f - (0.55f * exp((-(_e300) * _e300))))) * _e289);
}
let _e311 = phi_4213_;
phi_4212_ = _e311;
if (_e289 < 0f) {
let _e316 = given.uKind[2i];
let _e319 = (*p_9);
let _e321 = (*p_9);
let _e323 = dot((_e319 - vec2<f32>(-0.4f, 0.4f)), (_e321 - vec2<f32>(-0.4f, 0.4f)));
let _e330 = (*p_9);
param_39 = (_e330 * 60f);
let _e332 = noise_f((&param_39));
let _e334 = (*p_9);
param_40 = (_e334 * 5f);
let _e336 = noise_f((&param_40));
phi_4212_ = ((((_e316 * -(_e289)) * _e316) * (0.1f + (0.22f * exp((_e323 * -1.6f))))) * (0.85f + ((0.3f * _e332) * _e336)));
}
let _e341 = phi_4212_;
return _e341;
}
fn render_f(p_10: ptr<function, vec2<f32>>) -> vec3<f32> {
var ro: vec3<f32>;
var param_41: vec2<f32>;
var param_42: vec3<f32>;
var pl: vec3<f32>;
var param_43: vec2<f32>;
var turned: vec2<f32>;
var param_44: f32;
var param_45: f32;
var m_1: vec4<f32>;
var param_46: vec2<f32>;
var param_47: vec3<f32>;
var param_48: f32;
var param_49: vec3<f32>;
var param_50: f32;
var param_51: f32;
var param_52: f32;
var param_53: f32;
var param_54: f32;
var param_55: vec3<f32>;
var param_56: vec3<f32>;
var param_57: f32;
var param_58: f32;
var param_59: f32;
var param_60: f32;
var param_61: f32;
var param_62: f32;
var param_63: f32;
var param_64: vec3<f32>;
var param_65: vec3<f32>;
var param_66: vec3<f32>;
var param_67: f32;
var param_68: vec3<f32>;
var param_69: f32;
var param_70: f32;
var param_71: f32;
var param_72: f32;
var param_73: vec3<f32>;
var rd: vec3<f32>;
var param_74: f32;
var param_75: f32;
var pw: vec3<f32>;
var pl_1: vec3<f32>;
var param_76: f32;
var param_77: vec3<f32>;
var param_78: f32;
var param_79: f32;
var param_80: f32;
var param_81: f32;
var param_82: f32;
var param_83: vec3<f32>;
var param_84: vec3<f32>;
var param_85: f32;
var param_86: f32;
var param_87: f32;
var param_88: f32;
var param_89: f32;
var param_90: f32;
var param_91: f32;
var param_92: vec3<f32>;
var param_93: vec3<f32>;
var param_94: vec3<f32>;
var param_95: f32;
var param_96: vec3<f32>;
var param_97: f32;
var param_98: f32;
var param_99: f32;
var param_100: f32;
var param_101: vec2<f32>;
var param_102: vec3<f32>;
var phi_4313_: f32;
var phi_2477_: bool;
var phi_2484_: bool;
var phi_4314_: vec3<f32>;
var phi_2596_: bool;
var phi_4341_: f32;
var phi_4369_: vec3<f32>;
var phi_2667_: bool;
var phi_4319_: vec3<f32>;
var phi_4332_: f32;
var phi_4327_: vec3<f32>;
var phi_4320_: i32;
var phi_4364_: vec3<f32>;
var phi_4371_: f32;
var phi_4370_: vec3<f32>;
var phi_4331_: f32;
var phi_4326_: vec3<f32>;
var phi_2965_: bool;
var phi_4362_: vec3<f32>;
var phi_4322_: vec3<f32>;
var phi_4321_: f32;
var phi_3119_: bool;
var phi_3126_: bool;
var phi_4344_: vec3<f32>;
var phi_4347_: vec3<f32>;
var phi_3174_: bool;
var phi_3181_: bool;
var phi_4310_: vec3<f32>;
var phi_4309_: f32;
var phi_4311_: vec3<f32>;
var phi_4312_: vec3<f32>;
var local_5: f32;
var local_6: vec3<f32>;
let _e354 = given.uVar;
if (_e354 < 0.5f) {
let _e357 = given.uLoop;
let _e359 = (1.5707964f - (6.2831855f * _e357));
let _e362 = given.uOwn[1i];
let _e363 = max(_e362, 0f);
let _e365 = max(-(_e362), 0f);
let _e368 = given.uOwn[5i];
if (_e368 > 0f) {
phi_4313_ = (0.44f * _e368);
} else {
phi_4313_ = (0.8f * _e368);
}
let _e373 = phi_4313_;
let _e374 = (0.86f + _e373);
let _e376 = given.uTime;
let _e380 = (_e374 + (0.05f * sin((_e376 * 0.13f))));
let _e381 = sin(_e380);
let _e383 = -(cos(_e380));
ro = vec3<f32>(0f, 0.72f, -3f);
let _e388 = (*p_10)[0u];
let _e390 = (*p_10)[1u];
let _e394 = (_e362 != 0f);
let _e395 = !(_e394);
phi_2477_ = _e394;
if _e395 {
phi_2477_ = (_e368 != 0f);
}
let _e398 = phi_2477_;
phi_2484_ = _e398;
if !(_e398) {
let _e402 = given.uOwn[6i];
phi_2484_ = (_e402 > 0f);
}
let _e405 = phi_2484_;
phi_4314_ = normalize(vec3<f32>(_e388, (_e390 - 0.1f), 3f));
if _e405 {
let _e407 = max(-(_e368), 0f);
let _e408 = max(_e368, 0f);
let _e416 = (1f - _e363);
let _e424 = given.uOwn[6i];
let _e425 = max(_e424, 0f);
let _e428 = ((((1f + ((1.35f * _e363) * (2f - _e363))) - (0.5f * _e365)) * ((1f + ((0.18f * _e407) * _e416)) - (0.25f * _e408))) * (1f + (0.56f * _e425)));
ro[1u] = ((_e416 * sin(_e374)) - ((((((0.1485f + (0.05f * _e425)) - ((0.1485f * max(max(_e363, _e365), _e407)) * (1f - _e408))) - 0.1f) * _e428) * (3f - (_e416 * cos(_e374)))) * 0.33333334f));
let _e448 = (*p_10)[0u];
let _e450 = (*p_10)[1u];
phi_4314_ = normalize(vec3<f32>((_e448 * _e428), ((_e450 - 0.1f) * _e428), 3f));
}
let _e456 = phi_4314_;
let _e457 = ro;
let _e458 = dot(_e457, _e456);
let _e462 = ((_e458 * _e458) - (dot(_e457, _e457) - 1f));
let _e463 = (_e362 > 0f);
phi_2596_ = _e463;
if !(_e463) {
let _e467 = given.uOwn[3i];
phi_2596_ = (_e467 != 0f);
}
let _e470 = phi_2596_;
phi_4341_ = 1f;
if _e470 {
let _e471 = fwidth(_e462);
phi_4341_ = smoothstep(0f, max((2f * _e471), 0.0001f), _e462);
}
let _e476 = phi_4341_;
if (_e462 < 0f) {
let _e480 = given.uOwn[3i];
if (_e480 != 0f) {
let _e482 = (*p_10);
param_41 = _e482;
let _e483 = sfGround_f((&param_41));
param_42 = (_e483 * 1.3f);
let _e485 = screenOf_f((&param_42));
phi_4369_ = _e485;
} else {
phi_4369_ = vec3<f32>(0f, 0f, 0f);
}
let _e487 = phi_4369_;
return _e487;
}
let _e490 = (-(_e458) - sqrt(_e462));
let _e491 = ro;
let _e493 = (_e491 + (_e456 * _e490));
pl = vec3<f32>(_e493.x, dot(_e493, vec3<f32>(0f, _e383, -(_e381))), dot(_e493, vec3<f32>(0f, _e381, _e383)));
let _e501 = ((0.86f - (1.32f * _e363)) + (0.115f * _e365));
SEEDS = 13000f;
let _e504 = given.uOwn[0i];
let _e505 = (_e504 != 0f);
phi_2667_ = _e505;
if !(_e505) {
phi_2667_ = _e394;
}
let _e508 = phi_2667_;
if _e508 {
let _e509 = SEEDS;
SEEDS = floor(((_e509 * exp2(((2.3f * _e504) * select(1f, 0.75f, (_e504 > 0f))))) * (0.14f / (1f - _e501))));
}
let _e520 = SEEDS;
let _e524 = floor(((_e520 * (1f - _e501)) * 0.5f));
let _e526 = pl[2u];
let _e527 = (_e526 - _e501);
let _e530 = given.uOwn[3i];
let _e531 = (_e530 != 0f);
if _e531 {
let _e532 = (*p_10);
param_43 = _e532;
let _e533 = sfGround_f((&param_43));
phi_4319_ = _e533;
} else {
phi_4319_ = vec3<f32>(0f, 0f, 0f);
}
let _e535 = phi_4319_;
let _e538 = given.uOwn[6i];
let _e539 = (_e538 > 0f);
phi_4331_ = 0f;
phi_4326_ = vec3<f32>(0f, 0f, 0f);
if _e539 {
let _e542 = pl[2u];
let _e545 = (acos(clamp(_e542, -1f, 1f)) / acos(clamp(_e501, -1f, 1f)));
param_44 = _e359;
let _e547 = rot_f((&param_44));
let _e548 = pl;
turned = (_e547 * _e548.xy);
let _e552 = turned[1u];
let _e554 = turned[0u];
phi_4332_ = 0f;
phi_4327_ = vec3<f32>(0f, 0f, 0f);
phi_4320_ = 0i;
loop {
let _e558 = phi_4332_;
let _e560 = phi_4327_;
let _e562 = phi_4320_;
local_5 = _e558;
local_6 = _e560;
if (_e562 < 3i) {
let _e564 = f32(_e562);
let _e566 = (21f - (2f * _e564));
let _e567 = (atan2(_e552, (_e554 + 0.000001f)) * 0.15915494f);
let _e570 = ((_e567 * _e566) + (0.37f * _e564));
let _e571 = floor(_e570);
param_45 = ((_e571 - (floor((_e571 / _e566)) * _e566)) + (37f * _e564));
let _e578 = hash11_f((&param_45));
let _e590 = ((_e545 + -0.9f) / (((0.5f + (0.1f * _e564)) + (0.16f * _e578)) * _e538));
if ((_e590 < 0f) || (_e590 > 1f)) {
phi_4371_ = _e558;
phi_4370_ = _e560;
continue;
}
let _e605 = (((fract(_e570) - 0.5f) + (0.22f * (_e578 - 0.5f))) / max(((((0.46f - (0.04f * _e564)) * sqrt(clamp((_e590 * 4f), 0f, 1f))) * pow((1f - _e590), 0.5f)) * 1.15f), 0.001f));
param_46 = vec2<f32>(fract(_e567), 0.93f);
let _e614 = piece_f((&param_46));
m_1 = _e614;
let _e617 = given.uKind[3i];
let _e619 = m_1[3u];
if (_e619 > 0.004f) {
let _e622 = m_1[3u];
phi_4364_ = (_e614.xyz / vec3(_e622));
} else {
phi_4364_ = _e617;
}
let _e626 = phi_4364_;
let _e627 = m_1[3u];
let _e631 = mix(_e617, _e626, vec3((0.2f * clamp(_e627, 0f, 1f))));
let _e657 = given.uPad;
let _e661 = given.uHits;
phi_4371_ = max(_e558, smoothstep(1f, (1f - ((0.02f + (0.03f * _e578)) * 2f)), abs(_e605)));
phi_4370_ = mix((((((((_e631 * (vec3<f32>(0.3f, 0.3f, 0.3f) + (_e631 * 0.7f))) * (0.75f + (0.5f * _e578))) * (0.22f + (0.78f * smoothstep(0f, 0.6f, _e590)))) * (0.42f + (0.58f * clamp((((dot(_e493, vec3<f32>(-0.45f, 0.75f, -0.48f)) * 0.7f) + 0.35f) - (0.25f * _e605)), 0f, 1f)))) * (0.82f + (0.18f * sin((_e605 * 12f))))) * ((1.15f + (0.35f * _e657)) + (0.3f * _e661))) * (1.05f - (0.24f * _e564))), _e560, vec3(_e558));
continue;
} else {
break;
}
continuing {
let _e672 = phi_4371_;
let _e674 = phi_4370_;
phi_4332_ = _e672;
phi_4327_ = _e674;
phi_4320_ = (_e562 + 1i);
}
}
let _e1089 = local_5;
phi_4331_ = _e1089;
let _e1092 = local_6;
phi_4326_ = _e1092;
}
let _e677 = phi_4331_;
let _e679 = phi_4326_;
if (_e527 < -0.03f) {
phi_2965_ = _e531;
if !(_e531) {
phi_2965_ = _e539;
}
let _e683 = phi_2965_;
if _e683 {
param_47 = (mix(_e535, _e679, vec3(_e677)) * 1.3f);
let _e687 = screenOf_f((&param_47));
phi_4362_ = _e687;
} else {
phi_4362_ = vec3<f32>(0f, 0f, 0f);
}
let _e689 = phi_4362_;
return _e689;
}
param_48 = _e359;
let _e690 = rot_f((&param_48));
let _e691 = pl;
let _e693 = (_e690 * _e691.xy);
pl[0u] = _e693.x;
pl[1u] = _e693.y;
let _e698 = pl;
let _e699 = fwidth(_e698);
let _e706 = pl[1u];
let _e707 = pl[0u];
let _e709 = pl[2u];
let _e711 = SEEDS;
let _e715 = SEEDS;
let _e717 = pl[2u];
let _e718 = pl[2u];
let _e722 = (_e524 - 1f);
param_49 = _e698;
param_50 = atan2(_e706, _e707);
param_51 = ((((1f - _e709) * _e711) * 0.5f) - 0.5f);
param_52 = ((3.1415927f * _e715) * (1f - (_e717 * _e718)));
param_53 = _e722;
param_54 = 0f;
let _e723 = seedNear_f((&param_49), (&param_50), (&param_51), (&param_52), (&param_53), (&param_54), (&param_55));
let _e724 = param_55;
let _e725 = SEEDS;
let _e727 = sqrt((12.566371f / _e725));
let _e730 = given.uOwn[2i];
phi_4322_ = _e724;
phi_4321_ = _e723;
if (_e730 != 0f) {
let _e732 = pl[1u];
let _e733 = pl[0u];
let _e735 = pl[2u];
let _e737 = SEEDS;
let _e741 = SEEDS;
let _e743 = pl[2u];
let _e744 = pl[2u];
let _e748 = pl;
param_56 = _e748;
param_57 = atan2(_e732, _e733);
param_58 = ((((1f - _e735) * _e737) * 0.5f) - 0.5f);
param_59 = ((3.1415927f * _e741) * (1f - (_e743 * _e744)));
param_60 = _e722;
param_61 = 0f;
param_62 = _e727;
param_63 = _e723;
param_64 = _e724;
let _e749 = sfNear_f((&param_56), (&param_57), (&param_58), (&param_59), (&param_60), (&param_61), (&param_62), (&param_63), (&param_64));
let _e750 = param_64;
phi_4322_ = _e750;
phi_4321_ = _e749;
}
let _e752 = phi_4322_;
let _e754 = phi_4321_;
let _e755 = pl;
param_65 = _e755;
param_66 = _e493;
param_67 = _e754;
param_68 = _e752;
param_69 = _e524;
param_70 = _e727;
param_71 = (length(_e699) * 0.75f);
param_72 = exp(((2.2f - _e490) * 1.6f));
let _e756 = seeds_f((&param_65), (&param_66), (&param_67), (&param_68), (&param_69), (&param_70), (&param_71), (&param_72));
let _e757 = _e756.xyz;
phi_3119_ = _e394;
if _e395 {
phi_3119_ = _e531;
}
let _e761 = phi_3119_;
phi_3126_ = _e761;
if !(_e761) {
phi_3126_ = _e539;
}
let _e764 = phi_3126_;
phi_4344_ = (_e757 * smoothstep(-0.004f, 0.004f, _e527));
if _e764 {
phi_4344_ = mix(mix(_e535, _e679, vec3(_e677)), _e757, vec3(smoothstep(-0.004f, 0.004f, (_e527 / (1f - (0.85f * _e365))))));
}
let _e774 = phi_4344_;
phi_4347_ = _e774;
if (_e476 < 1f) {
phi_4347_ = mix(_e535, _e774, vec3(_e476));
}
let _e779 = phi_4347_;
param_73 = (_e779 * 1.3f);
let _e781 = screenOf_f((&param_73));
return _e781;
}
let _e783 = given.uLoop;
SEEDS = 1700f;
let _e788 = given.uOwn[0i];
let _e789 = (_e788 != 0f);
phi_3174_ = _e789;
if !(_e789) {
let _e793 = given.uOwn[1i];
phi_3174_ = (_e793 != 0f);
}
let _e796 = phi_3174_;
phi_3181_ = _e796;
if !(_e796) {
let _e800 = given.uOwn[5i];
phi_3181_ = (_e800 > 0f);
}
let _e803 = phi_3181_;
if _e803 {
let _e806 = given.uOwn[1i];
let _e813 = ((0.5586f - (0.33f * max(_e806, 0f))) + (0.66f * max(-(_e806), 0f)));
let _e819 = given.uOwn[5i];
let _e822 = ((1f + (0.35f * abs(_e806))) + (0.9f * max(_e819, 0f)));
if (_e806 != 0f) {
SA = sin(_e813);
CA = cos(_e813);
}
SLANT = (2.45f * _e822);
let _e827 = SEEDS;
let _e836 = SA;
SEEDS = floor((((((_e827 * exp2(((2f * _e788) * select(1f, 0.85f, (_e788 > 0f))))) * _e822) * _e822) * _e836) * 1.8867925f));
}
let _e841 = given.uTime;
let _e847 = (vec2<f32>(sin((_e841 * 0.13f)), cos((_e841 * 0.1f))) * 0.035f);
let _e848 = (*p_10);
let _e849 = (_e848 + _e847);
rd = normalize(vec3<f32>(_e849.x, _e849.y, 0.9f));
let _e856 = given.uOwn[5i];
if (_e856 != 0f) {
let _e858 = (*p_10);
let _e859 = (_e858 + _e847);
rd = normalize(vec3<f32>(_e859.x, _e859.y, (0.9f + (0.9f * max(-(_e856), 0f)))));
let _e868 = max(_e856, 0f);
param_74 = (0.46f * _e868);
let _e870 = rot_f((&param_74));
let _e871 = rd;
let _e873 = (_e870 * _e871.yz);
rd[1u] = _e873.x;
rd[2u] = _e873.y;
param_75 = (0.5f * _e868);
let _e879 = rot_f((&param_75));
let _e880 = rd;
let _e882 = (_e879 * _e880.xy);
rd[0u] = _e882.x;
rd[1u] = _e882.y;
}
let _e886 = SA;
let _e887 = CA;
let _e888 = (_e886 / _e887);
let _e890 = rd;
let _e894 = rd[2u];
let _e898 = ((_e888 * 3f) / max((length(_e890.xy) + (_e888 * _e894)), 0.02f));
let _e899 = (_e890 * _e898);
pw = _e899;
let _e901 = pw[2u];
let _e903 = CA;
let _e904 = ((3f - _e901) / _e903);
pl_1 = _e899;
param_76 = (-1.5707964f - (6.2831855f * _e783));
let _e905 = rot_f((&param_76));
let _e906 = pl_1;
let _e908 = (_e905 * _e906.xy);
pl_1[0u] = _e908.x;
pl_1[1u] = _e908.y;
let _e913 = pl_1[1u];
let _e914 = pl_1[0u];
let _e915 = atan2(_e913, _e914);
let _e916 = CA;
let _e921 = (normalize((_e899.xy + vec2<f32>(0.00001f, 0.00001f))) * -(_e916));
let _e922 = SA;
let _e927 = SEEDS;
let _e928 = SLANT;
let _e931 = SLANT;
let _e933 = ((_e927 * (_e904 / _e928)) * (_e904 / _e931));
let _e934 = (_e933 - 0.5f);
let _e935 = fwidth(_e899);
let _e938 = SA;
let _e941 = SEEDS;
let _e943 = pl_1;
param_77 = _e943;
param_78 = _e915;
param_79 = _e934;
param_80 = ((12.566371f * _e938) * _e933);
param_81 = (_e941 - 1f);
param_82 = 1f;
let _e944 = seedNear_f((&param_77), (&param_78), (&param_79), (&param_80), (&param_81), (&param_82), (&param_83));
let _e945 = param_83;
let _e946 = SLANT;
let _e948 = SLANT;
let _e950 = SA;
let _e952 = SEEDS;
let _e954 = sqrt(((((3.1415927f * _e946) * _e948) * _e950) / _e952));
let _e958 = exp(((1f - _e898) * 0.55f));
let _e961 = given.uOwn[2i];
phi_4310_ = _e945;
phi_4309_ = _e944;
if (_e961 != 0f) {
let _e963 = SA;
let _e966 = SEEDS;
let _e968 = pl_1;
param_84 = _e968;
param_85 = _e915;
param_86 = _e934;
param_87 = ((12.566371f * _e963) * _e933);
param_88 = (_e966 - 1f);
param_89 = 1f;
param_90 = _e954;
param_91 = _e944;
param_92 = _e945;
let _e969 = sfNear_f((&param_84), (&param_85), (&param_86), (&param_87), (&param_88), (&param_89), (&param_90), (&param_91), (&param_92));
let _e970 = param_92;
phi_4310_ = _e970;
phi_4309_ = _e969;
}
let _e972 = phi_4310_;
let _e974 = phi_4309_;
let _e977 = pl_1;
param_93 = _e977;
param_94 = normalize((vec3<f32>(_e921.x, _e921.y, -(_e922)) + vec3<f32>(-0.3f, 0.5f, -0.6f)));
param_95 = _e974;
param_96 = _e972;
let _e978 = SEEDS;
param_97 = _e978;
param_98 = _e954;
param_99 = (length(_e935) * 0.75f);
param_100 = _e958;
let _e979 = seeds_f((&param_93), (&param_94), (&param_95), (&param_96), (&param_97), (&param_98), (&param_99), (&param_100));
let _e980 = _e979.xyz;
let _e983 = given.uOwn[3i];
phi_4311_ = _e980;
if (_e983 > 0f) {
let _e985 = (*p_10);
param_101 = _e985;
let _e986 = sfPaper_f((&param_101));
let _e990 = SLANT;
phi_4311_ = mix(_e980, (_e986 * (0.75f + (0.25f * _e958))), vec3((_e983 * smoothstep(0.85f, 1.15f, (_e904 / _e990)))));
}
let _e997 = phi_4311_;
let _e1000 = given.uOwn[6i];
phi_4312_ = _e997;
if (_e1000 > 0f) {
let _e1002 = SLANT;
let _e1003 = (_e904 / _e1002);
let _e1006 = given.uKind[1i];
let _e1009 = given.uLevel;
let _e1013 = given.uPad;
let _e1016 = (mix(_e1006, vec3<f32>(1f, 0.97f, 0.9f), vec3<f32>(0.55f, 0.55f, 0.55f)) * ((0.75f + (0.35f * _e1009)) + (0.4f * _e1013)));
phi_4312_ = mix((_e997 + ((_e1016 * _e1000) * ((0.45f * exp((_e1003 * -5f))) + (0.6f * exp((_e1003 * -16f)))))), (_e1016 * 1.25f), vec3((_e1000 * smoothstep(0.075f, 0.06f, _e1003))));
}
let _e1034 = phi_4312_;
let _e1037 = given.uKind[0i];
let _e1039 = given.uDrone;
let _e1044 = given.uKind[1i];
let _e1046 = given.uPad;
let _e1051 = given.uKind[4i];
let _e1053 = given.uHits;
let _e1057 = given.uCue;
let _e1062 = (*p_10);
let _e1064 = length((_e1062 + _e847));
param_102 = ((_e1034 + (((((_e1037 * (0.3f + _e1039)) + (_e1044 * _e1046)) + (_e1051 * (clamp((_e1053 * 1.3f), 0f, 1f) + _e1057))) * 0.05f) * exp((_e1064 * -30f)))) * 1.3f);
let _e1071 = screenOf_f((&param_102));
return _e1071;
}
fn worldStand_f(p_11: ptr<function, vec2<f32>>) -> vec2<f32> {
var param_103: f32;
var phi_4378_: f32;
let _e287 = given.uStand[0u];
param_103 = _e287;
let _e288 = rot_f((&param_103));
let _e289 = (*p_11);
(*p_11) = (_e288 * _e289);
let _e293 = given.uBend[0u];
if (_e293 > 1.5f) {
let _e295 = (6.2831855f / _e293);
let _e296 = (*p_11);
let _e297 = length(_e296);
if (_e297 > 0.00001f) {
let _e300 = (*p_11)[1u];
let _e302 = (*p_11)[0u];
phi_4378_ = atan2(_e300, _e302);
} else {
phi_4378_ = 0f;
}
let _e305 = phi_4378_;
let _e312 = abs(((_e305 - (floor((_e305 / _e295)) * _e295)) - (3.1415927f / _e293)));
(*p_11) = (vec2<f32>(cos(_e312), sin(_e312)) * _e297);
}
let _e319 = given.uBend[1u];
let _e321 = (*p_11);
let _e322 = (*p_11);
let _e327 = (*p_11);
(*p_11) = (_e327 * max(0.2f, (1f + ((0.55f * _e319) * dot(_e321, _e322)))));
let _e331 = given.uBend[2u];
let _e334 = (*p_11)[1u];
let _e337 = given.uTime;
let _e341 = (*p_11)[1u];
let _e349 = (*p_11)[0u];
let _e354 = (*p_11)[0u];
let _e363 = (*p_11);
(*p_11) = (_e363 + (vec2<f32>((sin(((_e334 * 9f) + (_e337 * 0.53f))) + (0.6f * sin(((_e341 * 21f) - (_e337 * 0.71f))))), (sin(((_e349 * 8f) - (_e337 * 0.47f))) + (0.6f * sin(((_e354 * 19f) + (_e337 * 0.67f)))))) * (0.02f * _e331)));
let _e365 = (*p_11);
let _e368 = given.uStand[3u];
let _e372 = given.uStand;
return ((_e365 / vec2(_e368)) + _e372.yz);
}
fn main_1() {
var param_104: vec2<f32>;
var param_105: vec2<f32>;
var param_106: vec3<f32>;
var param_107: vec2<f32>;
var param_108: vec3<f32>;
var param_109: f32;
var param_110: vec3<f32>;
var param_111: vec2<f32>;
var phi_4175_: vec2<f32>;
var phi_4176_: vec3<f32>;
SLANT = 2.45f;
CA = 0.848f;
SA = 0.53f;
let _e292 = gl_FragCoord_1[0u];
let _e295 = given.uRes[1u];
let _e297 = gl_FragCoord_1[1u];
let _e299 = gl_FragCoord_1;
let _e304 = vec4<f32>(_e292, (_e295 - _e297), _e299.z, _e299.w).xy;
let _e306 = given.uRes;
let _e310 = ((_e304 - (_e306 * 0.5f)) / vec2(_e295));
let _e312 = given.uSize;
let _e315 = (_e310 / vec2((0.5f + _e312)));
let _e317 = given.uWorld;
let _e318 = (_e317 > 0.5f);
phi_4175_ = _e315;
if _e318 {
param_104 = _e315;
let _e319 = worldStand_f((&param_104));
phi_4175_ = _e319;
}
let _e321 = phi_4175_;
param_105 = _e321;
let _e322 = render_f((&param_105));
let _e323 = max(_e322, vec3<f32>(0f, 0f, 0f));
phi_4176_ = _e323;
if _e318 {
param_106 = _e323;
param_107 = _e310;
let _e324 = worldColour_f((&param_106), (&param_107));
phi_4176_ = _e324;
}
let _e326 = phi_4176_;
param_108 = _e326;
let _e328 = given.uHue;
param_109 = _e328;
let _e329 = hueShift_f((&param_108), (&param_109));
param_110 = _e329;
let _e330 = grade_f((&param_110));
let _e332 = given.uTime;
param_111 = (_e304 + vec2((fract(_e332) * 91.7f)));
let _e337 = hash21_f((&param_111));
let _e342 = clamp((_e330 + vec3(((_e337 - 0.5f) * 0.003921569f))), vec3<f32>(0f, 0f, 0f), vec3<f32>(1f, 1f, 1f));
fragColor = vec4<f32>(_e342.x, _e342.y, _e342.z, 1f);
return;
}
@fragment
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> @location(0) vec4<f32> {
gl_FragCoord_1 = gl_FragCoord;
main_1();
let _e3 = fragColor;
return _e3;
}
fn _naga_inverse_2x2_f32(m: mat2x2<f32>) -> mat2x2<f32> {
var adj: mat2x2<f32>;
adj[0][0] = m[1][1];
adj[0][1] = -m[0][1];
adj[1][0] = -m[1][0];
adj[1][1] = m[0][0];
let det: f32 = m[0][0] * m[1][1] - m[1][0] * m[0][1];
return adj * (1 / det);
}
