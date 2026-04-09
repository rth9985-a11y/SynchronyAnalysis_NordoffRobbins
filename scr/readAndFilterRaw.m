%{
Author: Reese Hsu
Date: 04/07/2026

readAndFilterRaw() takes raw data from the session (in Nordoff Robbins
study, this is the 4th column -- magnitude of acceleration) and applies a
4th order Butterworth filter with cutoff and sample rate determined by the
user

Parameters: (.mat) SessionFile, (float) Fc, (float) Fs 
Return: (.mat) filteredData

%}
function filteredData = readAndFilterRaw(SessionFile, Fc, Fs)

    % Load data, check for missing data (linearly interpolate), check for
    % non-finite/non-numerical values (replace with 0 if not)
    rawData = SessionFile; 
    rawData = fillmissing(rawData,'linear');
    rawData(~isfinite(rawData)) = 0; % Try linear interpolation here too?

    % Normalized cuttoff frequency
    % Fc and Fs defined by user as an argument 
    Wn = Fc / (Fs / 2);

    [LPa, LPb] = butter(4, Wn, 'low');

    filteredData = filtfilt(LPa, LPb, rawData);
    fprintf("Session successfully filtered!");
end