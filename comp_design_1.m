clc;
clear;
close all;

%% Problem 1: Define the Plant and Specifications
plant = tf(2, [1 2 0]); % G(s) = 2 / (s(s + 2))
desired_PM = 45;        % Phase Margin
desired_bandwidth = 10; % Desired closed-loop bandwidth 
ramp_error_target = 0.05; % Steady-State Ramp Error

% Plot the Original Bode Plot
figure;
margin(plant);
title('Original Bode Plot');
grid on;

% Calculate original phase margin and gain crossover frequency
[~, PM_original, ~, wc_original] = margin(plant);
fprintf('Original Phase Margin: %.2f degrees\n', PM_original);
fprintf('Original Gain Crossover Frequency: %.2f rad/s\n', wc_original);

%% Step 2: Gain Compensation for Steady-State Ramp Error
% Velocity constant Kv for ramp error
s = tf('s');
Kv_required = 1 / ramp_error_target;
Kv_plant = dcgain(s * plant);  
K_static = Kv_required / Kv_plant; 

% Compensated Plant with Static Gain
compensated_plant = K_static * plant;

% Check Ramp Error
Kv = dcgain(s * compensated_plant);
ramp_error = 1 / Kv;

%% Step 3: Phase-Lead Compensator Design
% Desired gain crossover frequency ωgc (based on bandwidth specification)
omega_gc = desired_bandwidth;

% Compute required phase lead angle
[~, phase_at_gc] = bode(compensated_plant, omega_gc);
phase_at_gc = phase_at_gc(:);
theta_lead = desired_PM - (-180 + phase_at_gc)+10;

% Calculate α and zero/pole frequencies for lead compensator
alpha_lead = (1 + sind(theta_lead)) / (1 - sind(theta_lead));
omega_z_lead = omega_gc / sqrt(alpha_lead);
omega_p_lead = omega_gc * sqrt(alpha_lead);

% Define Phase-Lead Compensator
lead_compensator = tf([1 omega_z_lead], [1 omega_p_lead]);

% Compensated Open-Loop Transfer Function with Lead
lead_compensated_OLTF = lead_compensator * compensated_plant;



% Calculate the New Phase Margin and Gain Crossover Frequency
[~, PM_final, ~, wc_final] = margin(lead_compensated_OLTF);


final_TF_1 = 6*lead_compensated_OLTF
[~, PM_final, ~, wc_final] = margin(final_TF_1);
fprintf('Phase Margin: %.2f degrees\n', PM_final);
% Print Final Results
fprintf('Ramp Error: %.2f%%\n', (1 / dcgain(s * final_TF_1)) * 100);
% Plot the Bode Plot of the Lead-Compensated System
figure;
margin(final_TF_1);
title('Final Bode Plot after lead compensation');
grid on;



closed_loop = final_TF_1/(1+final_TF_1);

% Bode plot of the closed-loop system to inspect the magnitude
[mag, phase, omega] = bode(closed_loop);

% Convert magnitude to dB
mag_dB = 20*log10(mag(:));


% Find the frequency where the magnitude is -3 dB from the low-frequency value
bw_index = find(mag_dB <= ( - 3), 1, 'first');  % Find first frequency where magnitude is -3 dB
bandwidth = omega(bw_index);  % Closed-loop bandwidth in rad/s

% Display the closed-loop bandwidth
disp(['Closed-loop bandwidth: ', num2str(bandwidth), ' rad/s']);


%% Problem 2: Define the Plant and Specifications
plant = tf(2, [1 2 0]); % G(s) = 2 / (s(s + 2))
desired_PM = 45;       
desired_bandwidth = 2;  
ramp_error_target = 0.05; 


% Calculate original phase margin and gain crossover frequency
[~, PM_original, ~, wc_original] = margin(plant);


%% Step 2: Gain Compensation for Steady-State Ramp Error
% Velocity constant Kv for ramp error
s = tf('s');
Kv_required = 1 / ramp_error_target;
Kv_plant = dcgain(s * plant);  
K_static = Kv_required / Kv_plant; 

% Compensated Plant with Static Gain
compensated_plant = K_static * plant;

% Check Ramp Error
Kv = dcgain(s * compensated_plant);
ramp_error = 1 / Kv;

%% Step 3: Phase-Lag Compensator Design

% Select a new gain crossover frequency 
omega_gc = 0.015 * desired_bandwidth; 

% Compute the phase at this new crossover frequency
[mag, phase_at_gc] = bode(compensated_plant, omega_gc);
phase_at_gc = phase_at_gc(:);
mag_at_gc = mag(:);

% Calculate required phase margin improvement
theta_lag = desired_PM - (-180 + phase_at_gc)-5;

% Calculate pole-zero ratio (α)
alpha_lag = (1 - sind(theta_lag)) / (1 + sind(theta_lag))+10;

% Calculate zero and pole locations
omega_z_lag = omega_gc * 0.1;       % Place zero at 10% of ω_gc
omega_p_lag = omega_z_lag / alpha_lag; 

% Define Phase-Lag Compensator
lag_compensator = tf([1 omega_z_lag], [1 omega_p_lag]);

% Compensated Open-Loop Transfer Function with Lag
lag_compensated_OLTF = lag_compensator * compensated_plant;



final_TF_2 = 0.06*lag_compensated_OLTF

[~, PM_final, ~, wc_final] = margin(final_TF_2);
fprintf('Phase Margin: %.2f degrees\n', PM_final);


% Print Final Results
fprintf('Ramp Error: %.2f%%\n', (1 / dcgain(s * final_TF_2)) * 100);
% Plot the Bode Plot of the Lag-Compensated System
figure;
margin(final_TF_2);
title('Final Bode Plot after lag compensation');
grid on;

closed_loop = final_TF_2/(1+final_TF_2);

% Bode plot of the closed-loop system to inspect the magnitude
[mag, phase, omega] = bode(closed_loop);

% Convert magnitude to dB
mag_dB = 20*log10(mag(:));


% Find the frequency where the magnitude is -3 dB from the low-frequency value
bw_index = find(mag_dB <=  - 3, 1, 'first');  % Find first frequency where magnitude is -3 dB
bandwidth = omega(bw_index);  

% Display the closed-loop bandwidth
disp(['Closed-loop bandwidth: ', num2str(bandwidth), ' rad/s']);