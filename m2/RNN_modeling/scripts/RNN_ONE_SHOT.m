clear
tic
warning("off")

M = [];
% Toggle defaults: rolling buffer ON, single precision ON
use_rolling_buffer = true; bufferSteps = 2; use_single_precision = true;
M = RNN_PARAMETERS(M, 1.2, 500); % set parameters with I_FF_mean = 1.2 µAcm-2 and n = 500
if use_single_precision, M.datatype = 'single'; else, M.datatype = 'double'; end
M.useRollingBuffer = use_rolling_buffer; M.bufferSteps = bufferSteps;
M = RNN_INITIALIZATION(M);
M = RNN_SIMULATION(M);
M = RNN_ANALYSIS(M);
M = RNN_GRAPHIC_PARAMETERS(M);
M = RNN_GRAPHICS(M);
M = RNN_DISPLAY(M);

toc