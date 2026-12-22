function [input_LUT_dSPACE,Tfin] = generate_input_signal(...
    Ts,t1,DeltaT,N,p,u_star,delta,delta_prbs)
% Configure and generate (time,input) pair for identification experiment,
% simulating actual hardware from practice (such as dSPACE).

assert(isscalar(N) && N == fix(N) && N >= 2 && N <= 11, ...
    'N must be an integer between 2 and 11.')
assert(isscalar(p) && p == fix(p) && p >= 1, ...
    'p must be a positive integer.')

% define time moments for switching
t2 = t1+DeltaT/2;
no_prbs_t = DeltaT/10;
t3 = t2+DeltaT+2*no_prbs_t;
t4 = t3+DeltaT/2;
t5 = t4+DeltaT+2*no_prbs_t;
t6 = t5+DeltaT/2;

% trapeze levels
u0 = u_star-delta;
u_st = u_star+delta;

num_points_total = round(t6/Ts);

t = 0:Ts:(num_points_total)*Ts;

u_trapz = ...
    u0.*(t < t1) + ...
    (u0 + (u_st - u0).*(t - t1)/(t2 - t1)).*(t >= t1 & t <= t2) + ...
    u_st.*(t > t2 & t < t3) + ...
    (u_st + (u0 - u_st).*(t - t3)/(t4 - t3)).*(t >= t3 & t <= t4) + ...
    u0.*(t > t4 & t < t5) + ...
    (u0 + (u_st - u0).*(t - t5)/(t6 - t5)).*(t >= t5 & t <= t6) + ...
    u_st.*(t > t6);

num_points_level = sum((t>=t2+no_prbs_t & t<=t3-no_prbs_t))+10;

u_PRBS = PRBS(N,num_points_level,p);

% ensure correct assignment dimensions
L_assignment1 = length(u_trapz(t>=t2+no_prbs_t & t<=t3-no_prbs_t));
u_trapz(t>=t2+no_prbs_t & t<=t3-no_prbs_t) = ...
    u_trapz(t>=t2+no_prbs_t & t<=t3-no_prbs_t) + ...
    (2*delta_prbs*u_PRBS(1:L_assignment1)'-delta_prbs);

% ensure correct assignment dimensions
L_assignment2 = length(u_trapz(t>=t4+no_prbs_t & t<=t5-no_prbs_t));
u_trapz(t>=t4+no_prbs_t & t<=t5-no_prbs_t) = ...
    u_trapz(t>=t4+no_prbs_t & t<=t5-no_prbs_t) + ...
    (2*delta_prbs*fliplr(u_PRBS(1:L_assignment2)')-delta_prbs);

u_dSPACE = u_trapz;
Tfin = t(end);

t_dSPACE = (0:length(u_dSPACE)-1)*Ts;
t_dSPACE = t_dSPACE(:);
u_dSPACE = u_dSPACE(:);
input_LUT_dSPACE = [t_dSPACE,u_dSPACE];

end

function u = PRBS(N,L,p)

    % Primitive-polynomial feedback taps for the register convention used
    % below.  N=8 requires four XOR inputs: {2,3,4,8}.
    taps = find_opt_config(N);

    % register initialization
    reg = ones(N,1);

    u = zeros(L,1);
    first = 1;
    while first <= L
        % insert in input signal the current value from the register
        last = min(first+p-1,L);
        u(first:last) = reg(end);

        % XOR/parity of all selected feedback positions
        new_bit = mod(sum(reg(taps)),2);

        % update new bit in register
        reg = [new_bit; reg(1:end-1)];
        first = last+1;
    end

end


function taps = find_opt_config(N)
    tap_table = {
        [1 2], ...       % N = 2
        [1 3], ...       % N = 3
        [3 4], ...       % N = 4
        [3 5], ...       % N = 5
        [5 6], ...       % N = 6
        [4 7], ...       % N = 7
        [2 3 4 8], ...   % N = 8
        [5 9], ...       % N = 9
        [7 10], ...      % N = 10
        [9 11]};         % N = 11

    taps = tap_table{N-1};
end
