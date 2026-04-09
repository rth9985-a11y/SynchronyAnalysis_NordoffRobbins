close all;
clc;

% Add functions to path
addpath('scr')
addpath('scr/wavelet-coherence-master')
%%
% Configuration
CONFIG = struct();
CONFIG.SENSOR_TYPE = "ACC";  % "ACC" for Accelerometer, "GYR" for Gyroscope
CONFIG.SIDE = 'R';           % 'R' for Right side, 'L' for Left side
CONFIG.FILTER_CUTOFF = 10;   % Filter cutoff frequency in Hz
CONFIG.TIME_STEP = 0.04;     % Time step in seconds (aka 25Hz)

%% Data Preparation 
% Load session information
load(fullfile('Info', 'allinfostr'), 'SessionNames');
SessionToLoad = {"Q4 day 1"};
[OriData, ParLabels] = prepareData(SessionToLoad, CONFIG);


%% Cross-Correlation Analysis for all sessions SocSensor Dataset
CC_CONFIG = struct();
CC_CONFIG.WINDOW_SIZE = 5.04;
CC_CONFIG.STEP_SIZE = 5.04/2;
% Max lag
CC_CONFIG.WCOEF = [0.5, 0.45, 0.4, 0.35, 0.3, 0.25, 0.2, 0.17, 0.15, 0.12, 0.1, 0.05, 0];
CC_CONFIG.REMOVE_GRAVITY = false;
CC_CONFIG.NORM_FLAG = true;
CC_CONFIG.WINDOW_NORM_FLAG = false;
CC_CONFIG.SCALE_OPT = "none";

CC_data = performCrossCorrelation(OriData, CONFIG.TIME_STEP, CC_CONFIG);


%% Visualize Cross-Correlation Results
sessionName = "Q4_day_1"; 
pairFields = fieldnames(CC_data.(sessionName));
pairIdx = 1;
selectedPairID = pairFields{pairIdx};

% --- THE FIX: Convert Cell to Numeric Matrix ---
rawCCData = CC_data.(sessionName).(selectedPairID);

if iscell(rawCCData)
    % If it's a cell containing one matrix, extract it
    fullCCMatrix = rawCCData{1}; 
else
    fullCCMatrix = rawCCData;
end

% Check if it's still a cell (sometimes they are nested)
if iscell(fullCCMatrix)
    fullCCMatrix = cell2mat(fullCCMatrix);
end

% --- Plotting ---
figure('Position', [100, 100, 1000, 600], 'Color', 'w');

subplot(2, 1, 1);
imagesc(fullCCMatrix); 
colorbar;
title(['Cross-Correlation Heatmap: ', strrep(selectedPairID, '_', ' ')]);
ylabel('Lag Index');
xlabel('Window Index');
axis xy; 

subplot(2, 1, 2);
% Plot the middle lag (usually the zero-shift)
midLag = round(size(fullCCMatrix, 1) / 2); 
plot(fullCCMatrix(midLag, :), 'LineWidth', 1.5);
grid on;
title(['Correlation Over Time at Central Lag (Index ', num2str(midLag), ')']);
ylabel('Correlation');
xlabel('Window Index');
ylim([-1 1]);