% This code is originally developed by Anna, Ph.D student at Kate Wassum
% lab (UCLA) to analyze fiber photometry data with GCaMP(Ca indicator) and
% isosbetic control (515 nm)

%For Mac
fn_photo = ['/Users/mtaira/Desktop/SharpeLab/DA_Backward/BC_data/DAStim/Rat_3_photom0.csv']; %path to file containing photometry data
fn_behavior = ['/Users/mtaira/Desktop/SharpeLab/DA_Backward/BC_data/DAStim/Rat_3_TTL0.csv']; %path to file containing behavioral data

% For windows
%fn_photo = ['\Users\Masa\Desktop\FP_DA_BC\Forward\Rat_2_Day1_photom.csv']; %path to file containing photometry data
%fn_behavior = ['\Users\Masa\Desktop\FP_DA_BC\Forward\Rat_2_Day1_TTL.csv']; %path to file containing behavioral data

%% Initial alignment of behaviiral and FP data

%load imaging & behavioral data
photoData_raw = load(fn_photo); %load GCaMP data file
behaviorData_raw = load(fn_behavior); %load the Med TTLs

%convert timestamps to seconds 
photoData_raw(:,1) = photoData_raw(:,1)./1000;
behaviorData_raw(:,1) = behaviorData_raw(:,1)./1000;

%plot raw gcamp
%plot(photoData_raw(:,1), photoData_raw(:,2))

%synchronize timestamps
imageStart = photoData_raw(1,1);
photoData_raw(:,1) = photoData_raw(:,1)-imageStart;
behaviorData_raw(:,1) = behaviorData_raw(:,1)-imageStart;
behaviorData_raw(find(behaviorData_raw(:,1)>photoData_raw(end,1)),:)=[];%remove behavior data time points that are past photometry time points
plot(photoData_raw(:,1), photoData_raw(:,2))

%% Visualization of backward conditioning data

evenData = photoData_raw(2:2:end,:);
oddData = photoData_raw(1:2:end,:);

figure
subplot(2,1,1)
plot(behaviorData_raw(:,1),behaviorData_raw(:,2),'-r'); % vizualing 20Hz stim (red line)
hold on 
plot(behaviorData_raw(:,1),behaviorData_raw(:,3),'-g'); % vizualing 50Hz stim (green line)
hold on 
xlim([0 photoData_raw(end, 1)])

ylabel('Behavioral event')
legend({'20Hz','50Hz'},'Location','north','Orientation','horizontal')

subplot(2,1,2) % visualzing signal traces
plot(evenData(:,1),evenData(:,2))
hold on
plot(oddData(:,1),oddData(:,2))
xlim([0 photoData_raw(end, 1)])
legend('even','odd')

hold off

%% Check whether there are dropped frames which would cause channels flip in the middle of recording.

IFI = diff(photoData_raw(:,1)); %finds inter-frame interval
plot(IFI) %plots difference in time between frames

%only need to run this if switching in the data is occurring, do not run otherwise
[~,droppedFrames] = findpeaks(IFI,'MinPeakProminence',0.05); %find any extra-long gaps between successive frames, change 0.05 threshold as needed

if ~isempty(droppedFrames)
    photoData_raw(droppedFrames,:) = [];
else
    droppedFrames = 0;
end

%% First part of recording sometimes is sometimes noisy. This part can remove the first 60 second of recording.

initial = 2394; % The range of data frames corresponding to first 60 seconds. Even number of recommeded in order not to cause the flip of signal and control channels

initial_time_points = photoData_raw(initial,1);
initial_delete_frames_medPC = (find(behaviorData_raw(:,1) >= 0): (find(behaviorData_raw(:,1) >= initial_time_points,1)-1))'; %finds same time period to delete from the medPC file

initial_subtract= photoData_raw(initial+1,1)-photoData_raw(1,1);

photoData_raw((1:1:initial)',:)=[];
photoData_raw(1:end,1)=photoData_raw(1:end,1)-initial_subtract;

behaviorData_raw(initial_delete_frames_medPC,:)=[];
behaviorData_raw((initial_delete_frames_medPC(1):end),1)=behaviorData_raw(initial_delete_frames_medPC(1):end,1)-initial_subtract;

%% Remove motion artifact 1: The case you want to remove the middle of data 
limit = [23047 24004];
time_points_delete=photoData_raw(limit,1); %determine the timepoints you are removing 

delete_frames=find(photoData_raw(:,1) <= time_points_delete(end) & photoData_raw(:,1) >= time_points_delete(1)); %choose which frames to delete
delete_frames_medPC=(find(behaviorData_raw(:,1) >= time_points_delete(1)): (find(behaviorData_raw(:,1) >= time_points_delete(end),1)-1))'; %finds same time period to delete from the medPC file

gcamp_time_subtract= photoData_raw(delete_frames(end)+1,1)-photoData_raw(delete_frames(1),1);
%medPC_time_subtract= behaviorData_raw(delete_frames_medPC(end)+1,1)-behaviorData_raw(delete_frames_medPC(1),1);

photoData_raw(delete_frames,:)=[];
behaviorData_raw(delete_frames_medPC,:)=[];

photoData_raw(delete_frames(1):end,1)=photoData_raw(delete_frames(1):end,1)-gcamp_time_subtract;
behaviorData_raw(delete_frames_medPC(1):end,1)=behaviorData_raw(delete_frames_medPC(1):end,1)-gcamp_time_subtract;

%% Remove motion artifact 2: The case you want to remove later part of data till the end
limit = [81173 81927];
delete_frames = (limit(1):1:limit(2))';
time_points_delete=photoData_raw(limit,1); %determine the timepoints you are removing 
delete_frames_medPC= (find(behaviorData_raw(:,1) >= time_points_delete(1))); %finds same time period to delete from the medPC file
photoData_raw(delete_frames,:)=[];
behaviorData_raw(delete_frames_medPC,:)=[];

%This is arbitrary and actually not important but worth running anyway. But this chunk of code will
%check for negative timestamps & add a buffer if necessary, this might
%occur because of the mismatch between when bonsai starts and medpc starts
if behaviorData_raw(1,1)<0;
    pad = abs(behaviorData_raw(1,1))+0.5;
    photoData_raw(:,1) = photoData_raw(:,1) + pad;
    behaviorData_raw(:,1) = behaviorData_raw(:,1) + pad;
end

%% assign data as gcamp/Dlight/GrabDA or iso: 
%Which even or odd signals correspond to which channels depend on session. 
%I usually assign the signal fluctuating more to Ca channel 

evenData = photoData_raw(2:2:end,:);
oddData = photoData_raw(1:2:end,:);

figure
plot(evenData(:,1),evenData(:,2))
hold on
plot(oddData(:,1),oddData(:,2))
legend('even','odd')
hold off

gcampData=oddData;
isosData=evenData;

%This section will look at your matrix with the iso and gcamp data, and see
%whether the length of those two matrices are the same size, if not it will
%delet a frame from the matrix that is the longest.
if length(gcampData(:,1))>length(isosData(:,1));
    gcampData(end,:) = [];
elseif length(isosData(:,1))>length(gcampData(:,1));
    isosData(end,:) = [];
end


%package uncorrected data for reference
gcamp_raw = tsd(gcampData(:,1),gcampData(:,2)); %this converts the gcamp data from a matrix to a tsd format
%where gcamp_raw.range is the timestamp and gcamp_raw.data is the gcamp values
isos_raw = tsd(isosData(:,1),isosData(:,2));

%% Fitting and scaling iso signal to Ca signal 1: Case where you want to process throughout session

temp_fit=fit(isosData(:,2),gcampData(:,2),fittype('poly1'));%, 'Robust','on'); %fit isos to gcamp
isos_fit=tsd(isosData(:,1), temp_fit(isosData(:,2))); %scale isos to gcamp on fit

%% Fitting and scaling iso signal to Ca signal 2: Case where you want to fit signals separately
% If you removed motion artifact happening in the middle of recording, we
% want to fit iso signal to Ca signal separately between before and after
% removed signals. Here, Only former and later iso signals are fit
% separately, and concatenate later. 

a = (delete_frames(1)-1)/2;

temp_fit1=fit(isosData((1:a),2),gcampData((1:a),2),fittype('poly1')); %fit isos to gcamp
temp_fit2=fit(isosData((a+1:end),2),gcampData((a+1:end),2),fittype('poly1')); % fit isos to Ca

isos_fit=tsd(isosData(:,1), vertcat(temp_fit1(isosData((1:a),2)),temp_fit2(isosData((a+1:end),2)))); %scale isos to gcamp on fit

%% Plotting Ca and scaled iso signal
figure
plot(gcampData(:,1),gcampData(:,2),isos_fit.range,isos_fit.data)
hold off

%% calculation of dF/F
df_F=(gcampData(:,2)-isos_fit.data)./isos_fit.data; %substract isos from gcamp and normalize to isos
gcamp_minus_isos_df_F=tsd(gcampData(:,1), df_F); %package df_f as TSD


figure
subplot(2,1,1)
plot(behaviorData_raw(:,1),behaviorData_raw(:,2),'-r');
hold on
plot(behaviorData_raw(:,1),behaviorData_raw(:,3),'-g');
hold on 
xlim([0 gcampData(end,1)])
legend({'20Hz','50Hz'},'Location','north','Orientation','horizontal')

subplot(2,1,2)
plot(gcampData(:,1),df_F(:,1)) %plot dF/F
xlim([0 gcampData(end,1)])
hold off

%% Align gcamp to medPC TTLs

%Convert all TTLs to a scale that is similar, this reduces variability
%between TTLs and puts them on the same scale
if max(behaviorData_raw(:,2))<1
    behaviorData_raw(:,2)=behaviorData_raw(:,2)*1000;
end

%now convert the med TTLs into ts variables and find the behavioral timestamp
%corresponding to the TTL onsets
nVars = size(behaviorData_raw,2);
medVars = cell(nVars-1,1);

for iV = 2:nVars
    clear signal tRise tFall
    signal = tsd(behaviorData_raw(:,1),behaviorData_raw(:,iV));
    [tRise, tFall]  = ttlEdges(signal);
    medVars{iV-1} = ts(tRise.data);
end

%% Baseline z-scoring (Based on Li et al., and Yoshida et al.,)
% In this process, we set signals at 5s before the reward onset as baseline
% and calculate z-score using those data.

titles={'20Hz','50Hz'};
[PSTH_df_F]=align_z_df_F_medPC(titles,gcamp_minus_isos_df_F,medVars,0,'20Hz',[-5 10],[-5 10]);
Baseline_z_PSTH = cell(2,2);
Baseline_z_PSTH(1,:) = titles;

% Extraction of baseline and calculate mu and SD for each trial
bid = find(PSTH_df_F{2,1}(:,1) <0); % Take before the onset of reward as baseline because this is during inter trial interval
baselines_20Hz_mu = mean(PSTH_df_F{2,1}(bid,(2:end)),1);
baselines_20Hz_sd = std(PSTH_df_F{2,1}(bid, (2:end)),1);

baselines_50Hz_mu = mean(PSTH_df_F{2,2}(bid,(2:end)),1);
baselines_50Hz_sd = std(PSTH_df_F{2,2}(bid, (2:end)),1);

z_20 = (PSTH_df_F{2,1}(:,(2:end)) - baselines_20Hz_mu)./baselines_20Hz_sd;
z_50 = (PSTH_df_F{2,2}(:,(2:end)) - baselines_50Hz_mu)./baselines_50Hz_sd;
   
Baseline_z_PSTH{2,1} = horzcat(PSTH_df_F{2,1}(:,1),z_20);
Baseline_z_PSTH{2,2} = horzcat(PSTH_df_F{2,2}(:,1),z_50);


Baseline_z_mu = cell(2,2);
Baseline_z_mu(1,:) = titles;

for i = 1:2
    Baseline_z_mu{2,i} = horzcat(Baseline_z_PSTH{2,i}(:,1), mean(Baseline_z_PSTH{2,i}(:,(2:end)),2));
end

