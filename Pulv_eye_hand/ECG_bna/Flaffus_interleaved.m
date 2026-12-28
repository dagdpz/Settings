%% Initialization
root_drive = 'Y:';%'/home/shamim/fileserver';

% initialize configuration structure
%cfg.spikes_version='ECG_TaskRest_Bacchus_state4'; %% this is for loading tuning table (?)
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
monkeys={'Flaffus'};
% 
sessions{1}=sort(unique([20160603, 20160608, 20160609,...
    20160616, 20160617, 20160622, 20160623, 20160629,20160630, 20160721, ...
    20160722])); 


cumulative_sessions=0;
for m=1:numel(monkeys)
    monkey=monkeys{m};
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
cfg.targets = {'dPul_R', 'dPul_L'};
cfg.combine_hemispheres = 1;
cfg.contra_ipsi_relative_to = 'target'; 

%% Settings for averaging TFR and evoked LFP based on conditions
cfg.condition(1).name='IHIS';
cfg.condition(1).color=[0 0 1];
cfg.condition(1).type=4;
cfg.condition(1).effector=4;
cfg.condition(1).hemifield=-1;
cfg.condition(1).reach_hand=-1;
cfg.condition(1).choice=0;
cfg.condition(1).completed=1;

cfg.condition(2).name='IHCS';
cfg.condition(2).color=[0 0 1];
cfg.condition(2).type=4;
cfg.condition(2).effector=4;
cfg.condition(2).hemifield=1;
cfg.condition(2).reach_hand=-1;
cfg.condition(2).choice=0;
cfg.condition(2).completed=1;


cfg.condition(3).name='CHIS';
cfg.condition(3).color=[0 0 1];
cfg.condition(3).type=4;
cfg.condition(3).effector=4;
cfg.condition(3).hemifield=-1;
cfg.condition(3).reach_hand=1;
cfg.condition(3).choice=0;
cfg.condition(3).completed=1;


cfg.condition(4).name='CHCS';
cfg.condition(4).color=[0 0 1];
cfg.condition(4).type=4;
cfg.condition(4).effector=4;
cfg.condition(4).hemifield=1;
cfg.condition(4).reach_hand=1;
cfg.condition(4).choice=0;
cfg.condition(4).completed=1;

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
% for operating on "filtered" data only
cfg.lfp.foi             = logspace(log10(2), log10(120), 60); %% add something to select frequency to start plotting...


cfg.lfp.timestep        = 0.01; %% in s
cfg.lfp.frequency_bands = [2 4; 4 8; 8 14; 14 30; 30 50; 50 70; 70 120];
cfg.lfp.n_cycles        = 5;
cfg.lfp.smoothWin       = 5;

cfg.lfp.Reref           = 0;
cfg.lfp.runICA          = 0;
%cfg.lfp.compare_conditions  = {[2 1]}; % task-rest
cfg.lfp.compare_conditions  = {}; % task-rest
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


%% spike settings
cfg.spk.analyses={'spike_histogram','spike_phase_ECG_cycle'};

cfg.spk.n_permutations=100; % number of shuffles required
cfg.spk.significance_window=[-0.25 0.25];
cfg.spk.PSTH_binwidth=0.01;
cfg.spk.kernel_type='gaussian';
cfg.spk.gaussian_kernel=0.02;
cfg.spk.N_phase_bins=64;

% unit exclusion criteria
cfg.spk.unit_exclusion.nCardiacCycles             = 600;

% A setting for spike population analysis
% If there are more than two conditions, choose pairs of conditions that
% you would like to plot scatters for. If you have only two conditions put
% then in the order that the 1st one will be plotted in x-axis and the 2nd
% one in the y-axis
%cfg.spk.compare_conditions = {[1 2]}; % rest vs. task
cfg.spk.compare_conditions = {}; % no comparisons

%% put corresponding settings in these subfields:
cfg.ecg.field=0;
cfg.cap.field=0;

%% settings for spike analysis
% for R-peak-triggered histograms
cfg.spk.histbins=0:0.05:1; % bins for RR duration histogram

cfg.spk.Fs = 2.44140625e+04; % sampling frequency of BB signal, Hz
cfg.spk.wf_times_ms = 1000 * (1/cfg.spk.Fs:1/cfg.spk.Fs:32/cfg.spk.Fs); % in ms
cfg.spk.wf_times_interp_ms = 1000 * (1/4/cfg.spk.Fs:1/4/cfg.spk.Fs:32/cfg.spk.Fs); % in ms
cfg.spk.peak_id = 10; % sample number of the trough in the spike waveform
cfg.spk.phase_bins          = linspace(0, 2*pi, cfg.spk.N_phase_bins+1);
cfg.spk.phase_bin_centers   = pi/cfg.spk.N_phase_bins : 2*pi/cfg.spk.N_phase_bins : 2*pi-pi/cfg.spk.N_phase_bins;
cfg.spk.lag_list            = [-11 -7 -3 0 3 7 11];

% %% settings for fitting functions
% cfg.fit.cos_mod      = fittype('a*cos(x-b)+c');% a - scaling factor, b - phase of the peak, c - intercept
% cfg.fit.vonMises_mod = fittype('a1*( exp( k1*(cos(x-t1)-1) ) - exp( -2*k1 ) ) / (1 - exp( -2*k1 )) + d1');
% cfg.fit.cos_lower    = [0 -pi -Inf];     % lower parameter bounds: scaling factor, phase, intercept
% cfg.fit.cos_upper    = [Inf 3*pi Inf]; % upper parameter bounds: scaling factor, phase, intercept
% cfg.fit.vMpos_lower  = [0 -10^6 exp(-4) -pi]; % scaling factor, intercept, kappa, phase
% cfg.fit.vMpos_upper  = [10^6 10^6 exp(4) 3*pi];
% cfg.fit.vMneg_lower  = [-10^6 -10^6 exp(-4) -pi];
% cfg.fit.vMneg_upper  = [0 10^6 exp(4) 3*pi];

% %% Settings to detect noisy trials - irrelevant for now
% % configuration for lfp noise rejection
% cfg.noise = [];
% % whether or not to apply noise rejection 
% % Set to 0 to accept all trials
% % Set to 1 to run the noise trial detection methods
% cfg.noise.detect = 1;
% % combination of methods to be used - future use
% % currently all methods are used together 
% cfg.noise.methods = {'amp', 'std', 'diff', 'pow'};
% % % threshold for lfp raw amplitude (number of std deviations from mean)
% cfg.noise.amp_thr = 6;
% % number of consecutive samples beyond threshold to be considered for marking 
% % a noisy trial
% cfg.noise.amp_N = 10;
% % no of standard deviations of trial LFP w.r.t LFP std of all trials
% cfg.noise.std_thr = 4;
% % threshold for lfp derivative (number of std deviations from mean)
% cfg.noise.diff_thr = 6;
% % number of consecutive samples beyond threshold to be considered for marking 
% % a noisy trial
% cfg.noise.diff_N = 10;
% % threshold for lfp power in number of standard deviations from mean
% cfg.noise.pow_thr = 4;
% % whether single trials should be plotted
% cfg.noise.plottrials = 0;