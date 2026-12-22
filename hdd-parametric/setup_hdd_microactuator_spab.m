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

%% PRBS calibration (deliberately incorrect)
% Estimate t1, tr, and ts from the step experiment, then replace the
% intentionally uncalibrated values below.
t1 = 0.0508;            % initial-condition attenuation interval [s]
N = 7;                  % selected number of register bits

% TODO: compute p using the rise time tr and the selected value of N
ts = 0.0347;
tr = 0.00067*4;           % 0.00067
                                            % p > meas_rep
p = max(1, round(tr/N/Ts));                 % PRBS clock divider
num_periods = 4;       % complete PRBS periods in each data segment

% TODO: verify T_spab >= ts; otherwise increase N and recompute p
T_spab = (2^N-1)*p*Ts;

DeltaT = num_periods*T_spab;

[input_LUT_dSPACE,Tfin] = generate_input_signal( ...
    Ts,t1,DeltaT,N,p,u_star,delta,delta_spab);

%% Data acquisition (use t, u, y to perform system identification)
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

linkaxes([ax1,ax2],'x')

%% System identification
i1 = 49750;
i2 = 58950;
i3 = 58951;
i4 = 68151; % palierul de jos, impartit in 2(qref)

% filtrare inainte de decimare
fs = 1/Ts;
fc = 2000;
ord = 4;
[b_filt, a_filt] = butter(ord, fc/(fs/2), 'low');
y_bt = filtfilt(b_filt, a_filt, y);
u_bt = filtfilt(b_filt, a_filt, u);

% decimare
t_dec = 12;
t_id = t(i1:t_dec:i2);
u_id = u(i1:t_dec:i2);
u_id_bt = u_bt(i1:t_dec:i2);
y_id = y(i1:t_dec:i2);
y_id_bt = y_bt(i1:t_dec:i2);

t_vd = t(i3:t_dec:i4);
u_vd = u(i3:t_dec:i4);
u_vd_bt = u_bt(i3:t_dec:i4);
y_vd = y(i3:t_dec:i4);
y_vd_bt = y_bt(i3:t_dec:i4);

% eliminare componenta continua
u_dc    = mean(u_vd);
u_dc_bt = mean(u_vd_bt);

u_id = u_id - mean(u_id);
u_vd = u_vd - mean(u_vd);
u_id_bt = u_id_bt - mean(u_id_bt);
u_vd_bt = u_vd_bt - mean(u_vd_bt);

y_id = y_id - mean(y_id);
y_vd = y_vd - mean(y_vd);
y_id_bt = y_id_bt - mean(y_id_bt);
y_vd_bt = y_vd_bt - mean(y_vd_bt);

% scalare
scale_y = 1e3;

y_id = y_id/scale_y;
y_vd = y_vd/scale_y;
y_id_bt = y_id_bt/scale_y;
y_vd_bt = y_vd_bt/scale_y;

% perioada de esantionare dupa decimare
Te_exp = t_id(2) - t_id(1);

figure;
subplot(2,2,1);
plot(t_id, u_id_bt, t_id, u_id);
subplot(2,2,3);
plot(t_id, y_id_bt, t_id, y_id);

subplot(2,2,2);
plot(t_vd, u_vd_bt, t_vd, u_vd);
subplot(2,2,4);
plot(t_vd, y_vd_bt, t_vd, y_vd);

dat_id    = iddata(y_id, u_id, Te_exp);          % nefiltrat
dat_vd    = iddata(y_vd, u_vd, Te_exp);
dat_id_bt = iddata(y_id_bt, u_id_bt, Te_exp);    % filtrat 2000 Hz
dat_vd_bt = iddata(y_vd_bt, u_vd_bt, Te_exp);

% intrari pentru simulare fara estimarea starii initiale
kc      = (i3 - t_dec*numel(u_vd)):t_dec:i4;
iv      = kc >= i3;
u_c     = u(kc)    - u_dc;       % intrare nefiltrata
u_c_bt  = u_bt(kc) - u_dc_bt;    % intrare filtrata

%% 2.a ARMAX - date NEFILTRATE (trece autocorelatia si intercorelatia -> bonus)
model_armax = armax(dat_id, [8,6,8,1])

figure;
compare(dat_vd, model_armax);

figure;
resid(dat_vd, model_armax);

%% 2.b Box-Jenkins - date FILTRATE 2000 Hz (trece intercorelatia)
model_bj = bj(dat_id_bt, [5,2,6,9,1])

figure;
compare(dat_vd_bt, model_bj);

figure;
resid(dat_vd_bt, model_bj);

%% 2.c FIR - date FILTRATE 2000 Hz (nB*Te >= ts)
nB = 363;
opt_fir = impulseestOptions('RegularizationKernel', 'TC');
model_fir = impulseest(dat_id_bt, nB, 1, opt_fir);

y_fir = sim(model_fir, u_c_bt);
figure;
plot(t_vd, [y_vd_bt, y_fir(iv) - mean(y_fir(iv))]);
legend('masurat', 'FIR'); xlabel('t [s]'); ylabel('y [um]'); grid on

figure;
resid(dat_vd_bt, model_fir);

%% 2.d Spatiul starilor - date NEFILTRATE, ordin 8 (3 moduri = 6 stari + 2 poli de ordin 1)
model_ss = ssest(dat_id, 8);

figure;
compare(dat_vd, model_ss);

figure;
resid(dat_vd, model_ss);

%% 3. Comparatie: FIT in simulare pe validarea nefiltrata, apoi numar de parametri
modele = {model_armax, model_bj, model_fir, model_ss};
nume   = {'ARMAX', 'BJ', 'FIR', 'SS'};
FIT    = zeros(4,1);
NrPar  = zeros(4,1);
for ii = 1:4
    ys = sim(modele{ii}, iddata([], u_c, Te_exp));   % iddata: merge si la modelul continuu (SS)
    ys = ys.y(iv) - mean(ys.y(iv));
    FIT(ii)   = 100*(1 - norm(y_vd - ys)/norm(y_vd - mean(y_vd)));
    NrPar(ii) = nparams(modele{ii});
end
tabel = table(nume', FIT, NrPar, 'VariableNames', {'Model','FIT','NrParametri'})

% intre modelele la cel mult 0.5 puncte de FIT-ul maxim, se alege cel cu cei mai putini parametri
cand = find(FIT >= max(FIT) - 0.5);
[~, j] = min(NrPar(cand));
fprintf('Cel mai bun model: %s\n', nume{cand(j)});

%% Modelele numerice, poli, zerouri, regim stationar
format long g
fprintf('Te = %g s, intarziere nk = 1\n', Te_exp);

disp('--- ARMAX ---'); [A, B, C] = polydata(model_armax)
disp('--- BJ ---');    [~, B, C, D, F] = polydata(model_bj)
disp('--- FIR ---');   g_fir = tfdata(model_fir, 'v')    % nB = 363, nk = 1
disp('--- SS ---');    A = model_ss.A, B = model_ss.B, C = model_ss.C, D = model_ss.D

for ii = [1 2 4]
    fprintf('--- %s ---\n', nume{ii});
    z = pole(modele{ii});
    if modele{ii}.Ts == 0        % ssest da model continuu: polii sunt deja in s
        s = z;
        z = exp(s*Te_exp);
    else
        z = z(abs(z) > 1e-6);
        s = log(z)/Te_exp;
    end
    poli = table(z, s, abs(s)/(2*pi), -real(s)./abs(s), ...
        'VariableNames', {'z','s','fn_Hz','zeta'})
    zerouri = zero(modele{ii})
end
for ii = 1:4
    fprintf('K (%s) = %.2f nm/V\n', nume{ii}, 1000*dcgain(modele{ii}));
end
format short
