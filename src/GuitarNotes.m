clc
clear
close all

fs = 44100;   %sampling frequency
dur = 2;

% Standard Open Guitar String Frequencies
notes = [82.41,110.00, 146.83, 196.00, 246.94, 329.63];
names = {'E2.wav','A2.wav','D3.wav','G3.wav','B3.wav','E4.wav'};

for k = 1:length(notes)

    f = notes(k);
    N = round(fs/f);

    % Initial pluck (noise burst)
    buffer = rand(1,N) - 0.5;

    y = zeros(1, fs*dur);
    y(1:N) = buffer;

    for i = N+1:length(y)

        % Karplus-Strong (averaging + feedback)
        y(i) = 0.998 * 0.5 * (y(i-N) + y(i-N+1));

    end

    % Normalize
    y = y / max(abs(y));

    % Save audio
    audiowrite(names{k}, y, fs);

    %PLAY SOUND
    sound(y, fs);
    pause(dur-1.5);   % wait before next note

end

disp('All guitar notes generated and played!')