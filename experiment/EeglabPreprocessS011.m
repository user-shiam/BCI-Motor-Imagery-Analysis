clear; clc; close all;

% paths 
dataDir    = 'D:\Artificial intelligence\Brain-Computer Interfaces (BCIs) for Neuroadaptive Technology\Report\DataSet\';
rawSet     = 'S011_L_vs_R_hand.set';       
cleanSet   = 'S011_L_vs_R_hand_CLEAN.set';  
epochedSet = 'S011_MI_epoched.set';        

visBand  = [1 40];     
epWin    = [-0.5 1.5]; 
baseMS   = [-200 0];   
muBand   = [8 13];
betaBand = [13 30];


[ALLEEG,EEG,CURRENTSET,~] = eeglab; 
EEG = pop_loadset('filename',rawSet,'filepath',dataDir);

preS = round(abs(epWin(1))*EEG.srate); postS = round(epWin(2)*EEG.srate);
lat  = round([EEG.event.latency]);
keep = (lat-preS>=1) & (lat+postS<=EEG.pnts);
EEG_C = EEG; EEG_C.event = EEG.event(keep);
EEG_C = eeg_checkset(EEG_C,'eventconsistency');
pop_saveset(EEG_C,'filename',cleanSet,'filepath',dataDir);

t = string({EEG_C.event.type}); nT1 = sum(t=="T1"); nT2 = sum(t=="T2");
fprintf('T1=%d  T2=%d  chance ~= %.1f%%\n',nT1,nT2,100*max(nT1,nT2)/max(1,nT1+nT2));


nyq = EEG.srate/2; lo = max(visBand(1),0.1); hi = min(visBand(2),nyq-1);
try
    EEG = pop_eegfiltnew(EEG,'locutoff',lo,'hicutoff',hi);
catch
    try, EEG = pop_eegfiltnew(EEG,'locutoff',lo);  end
end
EEG = pop_reref(EEG,[]); [ALLEEG,EEG] = eeg_store(ALLEEG,EEG,CURRENTSET);

EEG = pop_epoch(EEG,{'T1','T2'},epWin,'epochinfo','yes');
EEG = pop_rmbase(EEG,baseMS);
pop_saveset(EEG,'filename',epochedSet,'filepath',dataDir);


EEG_T1 = pop_selectevent(EEG,'type','T1','deleteevents','off','deleteepochs','on');
EEG_T2 = pop_selectevent(EEG,'type','T2','deleteevents','off','deleteepochs','on');


labels = {EEG.chanlocs.labels}; motor = {'C3','C4','Cz'};
[ok,ix] = ismember(motor,labels); chIdx = ix(ok);
if isempty(chIdx), chIdx = find(strcmpi('Cz',labels),1); end
if isempty(chIdx), chIdx = 1; end
tms = (0:EEG_T1.pnts-1)/EEG_T1.srate + EEG_T1.xmin; tms = tms*1000;
erp1 = squeeze(mean(EEG_T1.data(chIdx,:,:),3));
erp2 = squeeze(mean(EEG_T2.data(chIdx,:,:),3));
figure('Name','ERP T1 vs T2'); hold on; grid on;
plot(tms, -mean(erp1,1)); plot(tms, -mean(erp2,1));
xlabel('ms'); ylabel('uV'); legend('T1','T2'); xlim([tms(1) tms(end)]);


X = EEG_T1.data; [C,T,N] = size(X); K = floor(T/2)+1;
psdT1 = zeros(C,K);
for c=1:C
    s = zeros(1,K);
    for n=1:N
        x = double(squeeze(X(c,:,n))); x = x-mean(x);
        xf = fft(x); p = abs(xf).^2/T; p = p(1:K); p(2:end-1) = 2*p(2:end-1);
        s = s + p;
    end
    psdT1(c,:) = s/N;
end

X = EEG_T2.data; [C,T,N] = size(X); K = floor(T/2)+1;
psdT2 = zeros(C,K);
for c=1:C
    s = zeros(1,K);
    for n=1:N
        x = double(squeeze(X(c,:,n))); x = x-mean(x);
        xf = fft(x); p = abs(xf).^2/T; p = p(1:K); p(2:end-1) = 2*p(2:end-1);
        s = s + p;
    end
    psdT2(c,:) = s/N;
end
freqs = (0:K-1)*(EEG_T1.srate/2)/(K-1);

figure('Name','Spectra T1 vs T2');
semilogy(freqs,mean(psdT1,1)); hold on; semilogy(freqs,mean(psdT2,1));
xlim([5 40]); grid on; xlabel('Hz'); ylabel('PSD'); legend('T1','T2');

muIdx   = freqs>=muBand(1)   & freqs<=muBand(2);
betaIdx = freqs>=betaBand(1) & freqs<=betaBand(2);
muDiff   = 10*log10(mean(psdT2(:,muIdx),2))   - 10*log10(mean(psdT1(:,muIdx),2));
betaDiff = 10*log10(mean(psdT2(:,betaIdx),2)) - 10*log10(mean(psdT1(:,betaIdx),2));
if isfield(EEG.chanlocs(1),'X')
    figure('Name','Topo Delta mu');   topoplot(muDiff,  EEG.chanlocs,'electrodes','on'); colorbar;
    figure('Name','Topo Delta beta'); topoplot(betaDiff,EEG.chanlocs,'electrodes','on'); colorbar;
end
