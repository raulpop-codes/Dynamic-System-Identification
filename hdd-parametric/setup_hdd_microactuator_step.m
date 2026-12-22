%%
% Nume si prenume: Pop Raul
%

clearvars
clc

%% Magic numbers (replace with received numbers)
m = 5;
n = 10;

%% Process data (fixed, do not modify)
assert(isscalar(m) && m == fix(m) && any(m == 3:6), ...
    'm must be one of the group numbers 3, 4, 5, or 6.')
assert(isscalar(n) && n == fix(n) && n >= 1 && n <= 17, ...
    'n must be an integer between 1 and 17.')

student_id = n + 17*(m-3);
rng(67867967 + 224737*student_id, 'twister')
r = rand(28,1);

% Reduced modal coefficients of the piezoelectric HDD microactuator.
f1 = 250 + 90*r(1);
f2 = f1*(1.90 + 0.35*r(2));
f3 = f2*(2.05 + 0.40*r(3));

a1 = [
    2*pi*f1;
    2*pi*f2;
    2*pi*f3;
    0.025 + 0.025*r(4);
    0.020 + 0.025*r(5);
    0.018 + 0.022*r(6);
    45 + 15*r(7);
    35 + 12*r(8);
    25 + 10*r(9);
    1/(2*pi*(4200 + 1800*r(10)));
    0.96 + 0.08*r(11)
];

qref = 300;  % [nm], reference displacement for weak modal nonlinearity
a2 = [
    (0.05 + 0.10*r(12))*a1(1)^2/qref^2;
    (0.05 + 0.10*r(13))*a1(2)^2/qref^2;
    (0.05 + 0.10*r(14))*a1(3)^2/qref^2;
    1/(2*pi*(6500 + 2500*r(15)));
    0.0010 + 0.0015*r(16)
];

b0 = 0.96 + 0.08*r(17);            % head-position sensor gain
u_op_region = -2.5 + 5*r(28);      % PZT command operating point [V]

% Initial modal deflections/velocities, actuator voltage, and sensor state.
s18 = 2*(r(18) >= 0.5)-1;
s19 = 2*(r(19) >= 0.5)-1;
s20 = 2*(r(20) >= 0.5)-1;
s21 = 2*(r(21) >= 0.5)-1;
s22 = 2*(r(22) >= 0.5)-1;
s23 = 2*(r(23) >= 0.5)-1;
s24 = 2*(r(24) >= 0.5)-1;
s25 = 2*(r(25) >= 0.5)-1;

x0_slx = [
    s18*(4 + 10*abs(r(18)-0.5));
    s19*(1.0 + 2.5*abs(r(19)-0.5))*a1(1);
    s20*(3 + 8*abs(r(20)-0.5));
    s21*(0.8 + 2.0*abs(r(21)-0.5))*a1(2);
    s22*(2 + 6*abs(r(22)-0.5));
    s23*(0.6 + 1.5*abs(r(23)-0.5))*a1(3);
    s24*(0.03 + 0.10*abs(r(24)-0.5));
    s25*(3 + 10*abs(r(25)-0.5))
];

%% Experiment setup (fixed, do not modify)
Ts = 1e-5;  % [s], 100 kHz base simulation rate

A0 = zeros(8);
for ii = 1:3
    iq = 2*ii-1;
    iv = 2*ii;
    A0(iq,iv) = 1;
    A0(iv,iq) = -a1(ii)^2;
    A0(iv,iv) = -2*a1(ii+3)*a1(ii);
    A0(iv,7) = a1(ii+6)*a1(ii)^2;
end
A0(7,7) = -1/a1(10);
A0(8,[1,3,5]) = 1/a2(4);
A0(8,8) = -1/a2(4);

q = eig(A0);
assert(all(real(q) < 0), 'Generated process is not asymptotically stable.')

umin = -8;       % [V], PZT amplifier saturation
umax =  8;

ymin = -1000;    % [nm], head displacement sensor range
ymax =  1000;

sigma_u = 0.004 + 0.004*r(25);
sigma_y = 4 + 4*r(26);

whtn_Ts_in   = 3*Ts;
whtn_pow_in  = sigma_u^2*whtn_Ts_in*2;
whtn_seed_in = 39000 + 2*student_id;
q_in = (umax-umin)/pow2(12);

whtn_Ts_out   = 3*Ts;
whtn_pow_out  = sigma_y^2*whtn_Ts_out/6;
whtn_seed_out = 39001 + 2*student_id;
q_out = (ymax-ymin)/pow2(12);

% The acquisition hardware updates the recorded values only once every
% meas_rep solver steps.  Consequently, each measured sample appears
% meas_rep times in the raw u and y vectors.
meas_rep = 6 + floor(8*r(27));

clear A0 f1 f2 f3 ii iq iv q qref r sigma_u sigma_y ...
    s18 s19 s20 s21 s22 s23 s24 s25 student_id

%% Fixed input levels (do not modify)
u_star = u_op_region;  % central PZT command [V]
delta = 0.75;          % separation from the central level [V]
delta_spab = 0.30;     % PRBS amplitude around each level [V]

%% Step experiment
t_step = 0.10;         % step application time [s]
Tfin = 0.30;           % simulation duration [s]
u0 = u_star-delta;
u1 = u_star+delta;

% Piecewise-constant LUT; the same Simulink model is used for both the
% step and PRBS experiments.
input_LUT_dSPACE = [
    0,         u0;
    t_step-Ts, u0;
    t_step,    u1;
    Tfin,      u1
];

%% Data acquisition (use t, u, y only to calibrate the PRBS)
out = sim("hdd_microactuator_id.slx");

t = out.tout;
u = out.u;
y = out.y;

% Saturation check
tol_u = q_in/2;
tol_y = q_out/2;
sat_u = (u <= umin + tol_u) | (u >= umax - tol_u);
sat_y = (y <= ymin + tol_y) | (y >= ymax - tol_y);
if any(sat_u(:))
    warning('Input u is saturated. Reduce the input amplitude.')
end
if any(sat_y(:))
    warning('Output y is saturated. Reduce the input amplitude.')
end

figure
ax1 = subplot(2,1,1);
plot(t,u)
xlabel('t [s]')
ylabel('u [V]')
grid on

ax2 = subplot(2,1,2);
plot(t,y)
xlabel('t [s]')
ylabel('y [nm]')
grid on
hold on

linkaxes([ax1,ax2],'x')

%% Step-response measurements for PRBS calibration
% Determine graphically:
%   tr -- rise time after t_step;
%   ts -- settling time after t_step;
%   t1 -- time required for the initial-condition transient to decay.

%   Curs 5 19-21

i1 = 5077;
i2 =  8866;
i3 = 15953;
i4 = 24768;

t1 = t(i1);

u0  = mean(u(i1:i2));
ust = mean(u(i3:i4));
y0  = mean(y(i1:i2));
yst = mean(y(i3:i4));


y10 = y0 + .1 * (yst - y0);
y90 = y0 + .9 * (yst - y0);

subplot(2,1,2);
yline(y10);
yline(y90);

i5 = 10014;
i6 = 10081;
tr = (mean(t(i6:i6+1)) - mean(t(i5:i5+1)));

y98  = y0 + .98 * (yst - y0);
y102 = y0 + 1.02 * (yst - y0);
yline( y98);
yline(y102);

i7 = 10014;
i8 = 13484;
ts = t(i8) - t(i7);
% t1 = 0.0508
% tr = 0.00067
% ts = 0.0347