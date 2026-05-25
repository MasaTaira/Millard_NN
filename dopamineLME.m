%fake data
%dopamineResponse = rand(20*3,1);

% Make a variable of AUC which contain AUCs of each trial (which can be computed using AUC_EachTrial.m)
% in the order of 20HZ trial and 50Hz trial 

%grouping variables
ratID = cat(1,ones(20,1),ones(20,1)*2,ones(20,1)*3);
event = cat(1,ones(10,1),ones(10,1)*2); % event 1 = 20Hz and event 2 = 50Hz 
%trial = repmat(event,3,1);

%set up variables in a table, first you need to have each column as a seperate variable that is names as below (e.g. ratID, AUC, event- here, 50Hz, 20Hz, and food). 
ratID = categorical(ratID); %change your sorting columns into categorical variables not values (e.g. Rat ID and event, but want AUC as a value ebcause it is your DV). 
event = categorical(event);
tbl = table(AUC,ratID,event); %this puts it all into a table so you can run the below functions to test for the significance of your model. 

%regression equation
equation = 'AUC ~ event + (1|ratID)'; %AUC to an event taking into account the animals that signal comes from

%equation2 = 'AUC ~ event + ratID+ (1|ratID)'; %if you want a model that incoporates rat as a variable of interest 

%fit the model
mdl = fitlme(tbl,equation) % testing sigificance of your model (must refer to specific equation above