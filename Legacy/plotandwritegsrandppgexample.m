function void = plotandwritegsrandppgexample(comPort, captureDuration, fileName)
%PLOTANDWRITEGSRANDPPGEXAMPLE - Plot GSR and PPG data and write them to file
%
%  PLOTANDWRITEGSRANDPPGEXAMPLE(COMPORT, CAPTUREDURATION, FILENAME) plots
%  the GSR signal (kOhm) and the PPG signal (mV, from internal ADC A13)
%  from the Shimmer paired with COMPORT. The function will stream data for
%  a fixed duration of time defined by CAPTUREDURATION. The function also
%  writes the data in a tab delimited format to the file defined in
%  FILENAME.
%
%  The same script runs on a Shimmer3 and on a Shimmer3R: the columns are
%  found by signal name, with no check of the Shimmer version. It has been
%  run on both. The Shimmer needs the GSR+ expansion board.
%  The GSR range is set to auto range (4) here. The Shimmer stores its GSR
%  range. On a Shimmer3R a fixed range (for example one left by a Consensys
%  configuration) limits the reading to that range: the lowest range (8 to
%  63 kohm) shows exactly 63 for any skin resistance above it. A Shimmer3
%  does not limit the reading, so a fixed range that does not match the skin
%  resistance gives a value outside that range, which is not reliable. The
%  range the Shimmer had stored is printed when the example starts.
%
%  NOTE: The PPG takes a few seconds to settle after streaming starts, on a
%  Shimmer3 and on a Shimmer3R. On the bench it read near 0 mV for about 2
%  seconds on some units, and high (about 2.8 V) for 3 to 6 seconds on
%  another. Disregard the first 6 seconds of the PPG signal.
%
%  SYNOPSIS: plotandwritegsrandppgexample(comPort, captureDuration, fileName)
%
%  INPUT: comPort - String value defining the COM port number for Shimmer
%  INPUT: captureDuration - Numerical value defining the period of time
%                           (in seconds) for which the function will stream
%                           data from the Shimmer.
%  INPUT : fileName - String value defining the name of the file that data
%                     is written to in a tab delimited format.
%  OUTPUT: none
%
%  EXAMPLE: plotandwritegsrandppgexample('7', 30, 'testdata.dat')
%
%  See also plotandwriteexample ppgtoheartrateexample ShimmerHandleClass

addpath('./Resources/')                                                    % directory containing supporting functions

%% definitions

shimmer = ShimmerHandleClass(comPort);                                     % Define shimmer as a ShimmerHandle Class instance with comPort
SensorMacros = SetEnabledSensorsMacrosClass;                               % assign user friendly macros for setenabledsensors

firsttime = true;

% Note: these constants are only relevant to this examplescript and are not used
% by the ShimmerHandle Class
NO_SAMPLES_IN_PLOT = 500;                                                  % Number of samples that will be displayed in the plot at any one time
DELAY_PERIOD = 0.2;                                                        % A delay period of time in seconds between data read operations
numSamples = 0;


%%

if (shimmer.connect)                                                       % TRUE if the shimmer connects

    % Define settings for shimmer
    shimmer.setsamplingrate(102.4);                                        % Set the shimmer sampling rate to 102.4Hz
    shimmer.setinternalboard('GSR');                                       % Set the shimmer internal daughter board to 'GSR'
    fprintf('GSR range stored on the Shimmer: %s (4 = auto range)\n', num2str(shimmer.GsrRange));   % Show the stored GSR range before it is changed
    if (~shimmer.setgsrrange(4))                                           % Set the GSR range to auto range, so a fixed range stored on the Shimmer does not limit the reading
        disp('Warning: the GSR range could not be set to auto range. A fixed range stored on the Shimmer limits the GSR reading.');
    end
    shimmer.disableallsensors;                                             % disable all sensors
    shimmer.setenabledsensors(SensorMacros.GSR,1,SensorMacros.INTA13,1);   % Enable the GSR sensor and internal ADC A13 (the PPG signal)
    shimmer.setinternalexppower(1);                                        % Enable the internal expansion power, which the PPG needs

    if (shimmer.start)                                                     % TRUE if the shimmer starts streaming

        plotData = [];
        timeStamp = [];

        h.figure1=figure('Name','Shimmer GSR and PPG signals');            % Create a handle to figure for plotting data from shimmer
        set(h.figure1, 'Position', [100, 500, 800, 400]);

        elapsedTime = 0;                                                   % Reset to 0
        tic;                                                               % Start timer

        while (elapsedTime < captureDuration)

            pause(DELAY_PERIOD);                                           % Pause for this period of time on each iteration to allow data to arrive in the buffer

            [newData,signalNameArray,signalFormatArray,signalUnitArray] = shimmer.getdata('c');   % Read the latest data from shimmer data buffer, signalFormatArray defines the format of the data and signalUnitArray the unit

            if (firsttime==true && isempty(newData)~=1)
                firsttime = writeHeadersToFile(fileName,signalNameArray,signalFormatArray,signalUnitArray);
            end

            if ~isempty(newData)                                           % TRUE if new data has arrived

                dlmwrite(fileName, newData, '-append', 'delimiter', '\t','precision',16); % Append the new data to the file in a tab delimited format

                plotData = [plotData; newData];                            % Update the plotDataBuffer with the new data
                numPlotSamples = size(plotData,1);
                numSamples = numSamples + size(newData,1);
                timeStampNew = newData(:,1);                               % get timestamps
                timeStamp = [timeStamp; timeStampNew];

                if numSamples > NO_SAMPLES_IN_PLOT
                    plotData = plotData(numPlotSamples-NO_SAMPLES_IN_PLOT+1:end,:);
                end
                sampleNumber = max(numSamples-NO_SAMPLES_IN_PLOT+1,1):numSamples;

                gsrIndex = find(ismember(signalNameArray, 'GSR'));         % get signal indices by signal name
                ppgIndex = find(ismember(signalNameArray, 'Internal ADC A13'));

                set(0,'CurrentFigure',h.figure1);
                subplot(2,1,1);                                            % Create subplot
                plot(sampleNumber, plotData(:,gsrIndex));                  % Plot the GSR data
                legend([signalFormatArray{gsrIndex} ' ' signalNameArray{gsrIndex} ' (' signalUnitArray{gsrIndex} ')']);
                xlim([sampleNumber(1) sampleNumber(end)]);

                subplot(2,1,2);                                            % Create subplot
                plot(sampleNumber, plotData(:,ppgIndex));                  % Plot the PPG data
                legend([signalFormatArray{ppgIndex} ' PPG ' signalNameArray{ppgIndex} ' (' signalUnitArray{ppgIndex} ')']);
                xlim([sampleNumber(1) sampleNumber(end)]);
            end

            elapsedTime = elapsedTime + toc;                               % Stop timer and add to elapsed time
            tic;                                                           % Start timer

        end

        elapsedTime = elapsedTime + toc;                                   % Stop timer
        fprintf('The percentage of received packets: %d \n',shimmer.getpercentageofpacketsreceived(timeStamp)); % Detect loss packets
        shimmer.stop;                                                      % Stop data streaming

    end

    shimmer.disconnect;                                                    % Disconnect from shimmer

end
