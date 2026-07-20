clc
clear
close all force

% global variables used in GUI player
global baseSong fs ax player running

player=[];
running=true;

%% LOAD GUITAR NOTE FILES

% reading guitar note audio files
[E2,fs] = audioread('E2.wav');
[A2,~]  = audioread('A2.wav');
[D3,~]  = audioread('D3.wav');
[G3,~]  = audioread('G3.wav');
[B3,~]  = audioread('B3.wav');
[E4,~]  = audioread('E4.wav');

% convert signals to row vectors
E2=E2'; A2=A2'; D3=D3'; G3=G3'; B3=B3'; E4=E4';

% duration of one note
dur = 0.330;

% number of samples for one note
L = round(dur*fs);

%% CREATE NOTES FROM FILES

G = G3(1:L);      % G note

Dshort = D3(1:L); % short D note
Dlong  = D3(1:round(2*L)); % long D note

% superposition: mix E4 with B3 so it sounds smoother
Eshort = 0.1*E4(1:L) + 0.9*B3(1:L);

% small smoothing to make sound more natural
Eshort = smoothdata(Eshort,'gaussian',2);

% small delayed addition (like guitar vibration)
Eshort = Eshort + 0.1*[Eshort(2:end) 0];

Bshort = B3(1:L);
Blong  = B3(1:round(2*L));

%% ADD SMALL RESONANCE TO NOTES

% adding delayed version of same signal
% this makes sound a bit fuller

G = G + 0.15*[G(2:end) 0];

Dshort = Dshort + 0.15*[Dshort(2:end) 0];
Dlong  = Dlong  + 0.15*[Dlong(2:end) 0];

Bshort = Bshort + 0.15*[Bshort(2:end) 0];
Blong  = Blong  + 0.15*[Blong(2:end) 0];

%% PAUSES BETWEEN MELODY

p1 = zeros(1,round(0.03*fs)); % small pause
p2 = zeros(1,round(0.25*fs)); % bigger pause

%% MELODY STRUCTURE

% combining notes to form melody lines

line1 = [G G G Dshort Eshort Eshort Dlong];
line2 = [Eshort Eshort Dshort Dshort Blong];
line3 = [Dshort G G G Dshort Eshort Eshort Dlong];
line4 = [Eshort Eshort Dshort Dshort Blong];

%% FINAL SONG

% joining melody lines and pauses

baseSong = [ ...
line1 p1 ...
line2 p2 ...
line3 p1 ...
line4 p2 ...
line1 p1 ...
line2 p2 ...
line3 p1 ...
line4 p2 ...
line1 p1 ...
line2 p2 ...
];

%% ADD SMALL ECHO

% echo created by adding delayed version of signal

baseSong = baseSong + 0.1*[zeros(1,2000) baseSong(1:end-2000)];

%% NORMALIZE AUDIO

% keep amplitude between -1 and 1

baseSong = 0.6 * baseSong;
baseSong = smoothdata(baseSong,'gaussian',2);
baseSong = baseSong / max(abs(baseSong));

%% SAVE FINAL SONG

audiowrite('melody.wav', baseSong, fs);

%% GUI WINDOW

f = figure('Name','Guitar Music Player',...
'Position',[400 200 750 420],...
'MenuBar','none',...
'ToolBar','none',...
'NumberTitle','off',...
'CloseRequestFcn',@(src,event) closePlayer(src));

ax = axes('Parent',f,'Units','normalized',...
'Position',[0.08 0.12 0.85 0.45]);

%% BUTTONS

uicontrol(f,'Style','pushbutton','String','Normal',...
'Position',[60 330 110 40],'FontSize',11,...
'Callback',@(src,event) playSong(1));

uicontrol(f,'Style','pushbutton','String','Pitch Up',...
'Position',[200 330 110 40],'FontSize',11,...
'Callback',@(src,event) playSong(2));

uicontrol(f,'Style','pushbutton','String','Pitch Down',...
'Position',[340 330 110 40],'FontSize',11,...
'Callback',@(src,event) playSong(3));

uicontrol(f,'Style','pushbutton','String','Loudness Boost',...
'Position',[480 330 130 40],'FontSize',11,...
'Callback',@(src,event) playSong(4));

uicontrol(f,'Style','pushbutton','String','Echo',...
'Position',[640 330 90 40],'FontSize',11,...
'Callback',@(src,event) playSong(5));

%% PLAY FUNCTION

function playSong(option)

global baseSong fs ax player running

% stop previous audio if playing
if ~isempty(player)
    stop(player)
end

song = baseSong;
playfs = fs;

%% APPLY EFFECTS

if option==2
    playfs = fs*1.25; % pitch up

elseif option==3
    playfs = fs*0.80; % pitch down

elseif option==4
    song = song * 2;  % louder sound

elseif option==5
    
    % multiple delays added for echo
    
    d1 = round(0.35*fs);
    d2 = round(0.60*fs);
    d3 = round(0.90*fs);

    song = song ...
    +0.6*[zeros(1,d1) song(1:end-d1)] ...
    +0.4*[zeros(1,d2) song(1:end-d2)] ...
    +0.25*[zeros(1,d3) song(1:end-d3)];
end

% normalize again
if option ~= 4
    song = song / max(abs(song));
end

% play audio
player = audioplayer(song,playfs);
play(player)

%% WAVEFORM DISPLAY

% show waveform while song is playing

visualSong = song(1:200:end); % skip samples for faster plotting
N = length(visualSong);
window = 300;

for i=1:20:N-window

    if ~running || ~isplaying(player) || ~isvalid(ax)
        break
    end

    segment = visualSong(i:i+window);

    plot(ax,segment,'LineWidth',2)
    
    ylim(ax,[-1 1])
    
    title(ax,'Live Audio Waveform')
    xlabel(ax,'Sample Index (n)') % horizontal axis
    ylabel(ax,'Amplitude x[n]')   % vertical axis

    drawnow
    pause(0.02)
end

end

%% CLOSE PLAYER

function closePlayer(fig)

global player running

running=false;

if ~isempty(player)
    stop(player)
    player = [];
end

delete(fig)

end