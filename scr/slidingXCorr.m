function [cc_matrix, lags_sec, time_axis] = slidingXCorr(sig1, sig2, fs, window_sec, step_sec)
    % COMPUTE_SLIDING_XCORR Computes cross-correlation over moving windows
    %
    % Inputs:
    %   sig1, sig2 : Input signal vectors
    %   fs         : Sampling frequency (Hz)
    %   window_sec : Window duration in seconds
    %   step_sec   : Step size (slide) in seconds
    %
    % Outputs:
    %   cc_matrix  : Matrix of correlation coefficients [Lags x Windows]
    %   lags_sec   : Vector of lag values in seconds (Y-axis)
    %   time_axis  : Vector of window center times in seconds (X-axis)

    % 1. Setup windowing parameters in samples
    win_size = round(window_sec * fs);
    step_size = round(step_sec * fs);
    max_lag = win_size - 1;
    
    % Ensure signals are column vectors and equal length
    sig1 = sig1(:); 
    sig2 = sig2(:);
    min_len = min(length(sig1), length(sig2));
    
    % 2. Define window start indices
    start_indices = 1:step_size:(min_len - win_size + 1);
    num_windows = length(start_indices);
    
    % 3. Preallocate
    lags_sec = (-max_lag:max_lag) / fs;
    cc_matrix = zeros(length(lags_sec), num_windows);
    time_axis = zeros(1, num_windows);
    
    % 4. Slide the window
    for i = 1:num_windows
        idx = start_indices(i) : (start_indices(i) + win_size - 1);
        
        % Normalize 'coeff' scales results between -1 and 1
        [c, ~] = xcorr(sig1(idx), sig2(idx), max_lag, 'coeff');
        
        cc_matrix(:, i) = c;
        time_axis(i) = (start_indices(i) + win_size/2) / fs;
    end
end