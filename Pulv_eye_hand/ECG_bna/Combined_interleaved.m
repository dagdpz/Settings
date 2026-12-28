%% Initialization
root_drive = 'Y:';%'/home/shamim/fileserver';

% initialize configuration structure
%cfg.spikes_version='ECG_TaskRest_Bacchus_state4'; %% this is for loading tuning table (?)
cfg.lfp.min_triggers_per_condition=10;


cfg.spikes_version='Interleaved_2026'; %% this is for loading tuning table (?)
cfg.process_per_session=0;
cfg.process_population=1;
cfg.process_LFP=1;
cfg.process_spikes=0;
cfg.process_ECG=0;
cfg.process_MUA=0;
cfg.plot_per_site=0;

cfg.save_fig_format={'pdf'};
   
cfg.spk.jitter_method= 'uniform dithering';%'train_jitter';%'interval_jitter';'trigger_jitter'

%% what and how to process things in spike analysis
cfg.spk.compute_unit_subsets      = 0;
cfg.spk.move_files                = 0;

% if we want to apply exclusion criteria from spike analysis
cfg.spk.apply_exclusion_criteria  = 0; % 0 if you want exclusion, 1 - otherwise
cfg.spk.unit_list                 = 'unitInfo_after_exclusion';
% for ecg-related exclusion criteria
cfg.spk.ecg_exclusion_criteria    = 0;
cfg.spk.compute_spike_histograms  = 1;
cfg.spk.plot_spike_histograms     = 1;
cfg.spk.compute_spike_phase       = 0;
cfg.spk.plot_spike_phase          = 0;

%% Settings for data folders

% absolute path to the folder where the results of analysis should be stored

% cfg.monkey='Bacchus';
% info about sessions to be analysed
% should be a 1 x N struct, N = number of sessions to analyse
% the struct should contain the following fields:
%       Monkey:         name of monkey (string)
%       Date:           recording date (string of format YYYYMMDD)
%       Input_file:     Absolute path to the file containing LFP data for the session
%       'Input_ECG_combined', 'Y:/Data/Bacchus_phys_combined_monkeypsych_TDT/20191213', ...

ephys_folder=[root_drive,filesep,'Projects',filesep,project,filesep,'ephys',filesep,cfg.spikes_version filesep];
ecg_preprocess_folder=[root_drive,filesep,'Data',filesep,'BodySignals',filesep,'ECG_CAP'];
cfg.monkeys={'Flaffus','Linus'};
% 
sessions{1}=sort(unique([20160603, 20160608, 20160609,...
    20160616, 20160617, 20160622, 20160623, 20160629,20160630, 20160721, ...
    20160722])); 
sessions{2}=sort(unique([20160513, 20160518, 20160520, 20160526, 20160527])); 

cumulative_sessions=0;
for m=1:numel(cfg.monkeys)
    monkey=cfg.monkeys{m};
    for s=1:numel(sessions{m})
        cumulative_sessions=cumulative_sessions+1;
        date=num2str(sessions{m}(s));
        cfg.session_info(cumulative_sessions) = ...
            struct('Monkey',        monkey, ...
            'Date',                 date, ...
            'Input_ECG',            [''], ... %% folders have different structures... filesep date 
            'Input_ECG_preproc',    {{['']}},...
            'Input_spikes',         [ephys_folder 'population_' monkey '_' date '.mat'],...
            'Input_trials',         [ephys_folder 'trials_' monkey '_' date '.mat'],...
            'Input_LFP',            {{[ephys_folder 'sites_' monkey '_' date '*.mat']}},...
            'Input_WC',             ['']);
            %'Input_WC',             [root_drive,filesep,'Data',filesep,'Sortcodes',filesep,monkey, '_phys' filesep date filesep 'WC' filesep]);
    end
end

% targets to be included in the analysis
% should be a cell array of strings which indicate the target names
% the target names should be same as the target field in the LFP data
% structure
% Those targets which are not in the analysed sessions will be ignored
% Example:
% 1. cfg.targets = {'MIPa_R', 'MIPa_L', 'dPul_R', 'dPul_L'}; 
cfg.targets = {'dPulv_R', 'dPulv_L'};
cfg.combine_hemispheres = 1;
cfg.contra_ipsi_relative_to = 'target'; 

%% Settings for averaging TFR and evoked LFP based on conditions
cfg.condition(1).name='IS';
cfg.condition(1).color=[1 0 0];
cfg.condition(1).hemifield=-1;
cfg.condition(1).reach_hand=[1 2];

cfg.condition(2).name='CS';
cfg.condition(2).color=[0 1 0];
cfg.condition(2).hemifield=1;
cfg.condition(2).reach_hand=[1 2];


cfg.condition(3).name='IH';
cfg.condition(3).color=[0 0 1];
cfg.condition(3).hemifield=[-1 1];
cfg.condition(3).reach_hand=1;


cfg.condition(4).name='CH';
cfg.condition(4).color=[1 0 1];
cfg.condition(4).hemifield=[-1 1];
cfg.condition(4).reach_hand=2;


for c=1:numel(cfg.condition)
    cfg.condition(c).type=4;
    cfg.condition(c).effector=4;
    cfg.condition(c).choice=0;
    cfg.condition(c).completed=1;
end

%% define events - only shared 
% cfg.analyse_states = {'Fixation',     'state',2,	-0.3,   0.8;...
%                       'Delay Period', 'state',6,	-0.5,   0.8;...
%                       'Saccade',      'state',60,	-0.70,  0.45;...
%                       'Reach',        'state',62,	-0.90,  0.65;...
%                       'Movement',     'state',68,	-0.90,  0.45};
cfg.analyse_states = {'Cue', 'state',6,	-0.5,   0.8;...
                      'Reach',        'state',62,	-0.90,  0.7};
                  
%% LFP settings
cfg.lfp.filter          = {1,1,[]};
cfg.lfp.n_permutations  = 100; % number of shuffles required

cfg.spk.n_permutations=100; % number of shuffles required
% for operating on "filtered" data only
cfg.lfp.foi             = logspace(log10(2), log10(120), 60); %% add something to select frequency to start plotting...


cfg.lfp.timestep        = 0.01; %% in s
cfg.lfp.frequency_bands = [2 4; 4 8; 8 14; 14 30; 30 50; 50 70; 70 120];
cfg.lfp.n_cycles        = 5;
cfg.lfp.smoothWin       = 5;

cfg.lfp.Reref           = 0;
cfg.lfp.runICA          = 0;
%cfg.lfp.compare_conditions  = {[2 1]}; % task-rest
cfg.lfp.compare_conditions  = {{2,1} {4,3}}; 
cfg.lfp.compare_targets     = {}; 
cfg.lfp.removeComplete  = 1;

% method to be used for surrogate normalization
% can be 'zscore', 'not normalized', 'subtraction', 'division'
% 'subtraction'- difference between real and shuffled variable
% P_norm(t,f) = mean(real) - mean(surrogates)
% 'division' - P_norm(t,f) = mean(real)/mean(surrogates)
% 'zscore' - P_norm(t,f) = (mean(real) - mean(surrogates)) / std(surrogates)
cfg.lfp.normalization = 'zscore';

% method to be used for measuring the Statistical Significance of the real
% data based on the results of shuffled data.
%cfg.lfp.significance_method = '95Conf_intrvl';
