function [Area, Area_Mu] = AUC_EachTrial(PSTH, range)
% Output
% Area: AUC for each trial
% Area_Mu: Mean across trials
% Input
% PSTH: Normally, you would put Baseline_z_PSTH here
% range: from which time to which time you want to use to calculate AUC can
% be set like [0 2]
% For example, you can type a following line in Command Window
% [Area_Rat2, Area_Mu_Rat2] = AUC_EachTrial(Baseline_z_PSTH, [0 2]);

%% Setting up varible 'Area'

n = size(PSTH,2); 
Area = cell(2,n);
Area(1,:) = PSTH(1,:);

%% Find where is the data range used for AUC

Time = PSTH{2,1}(:,1);
id = find(Time >= range(1) & Time <= range(2));

% if range(1) == 0 && range(2) > 0
%     pid = find(Time >= range(1) & Time <= range(2));
% elseif range(1) < 0 && range(2) == 0
%     pid = find(Time >= range(1) & Time < range(2));
% end

%% Calcuate AUC for each trial (variable 'AUC') and put into the cell 'Area'

for i = 1:n
    Signal = PSTH{2,i}(:,(2:end)); 
    AUC = trapz(Time(id),Signal(id,:),1); %AUC of each trial (array of 1 x # trials)
    Area{2,i} = AUC;
end

%% Calculate mean across trials for each behavioral events (e.g. for 20Hz and 50Hz)

Area_Mu = cellfun(@mean,Area(2,:)); % Mean across trials are put in the same order as the cell 'Area'

end
