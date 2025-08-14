% /*
%  * @Descripttion: 
%  * @version: 
%  * @Author: Ke Wang
%  * @Date: 2024-10-11 15:30:35
%  * @LastEditors: Ke Wang
%  * @LastEditTime: 2024-10-11 15:30:48
%  */
function mpc = EPSdata
global EPS_contingency_list t t_eps_contingency P_chp0_hslack; %#ok<*GVMIS>
% global EPS_contingency_list t t_eps_contingency P_chp0_hslack; %#ok<*GVMIS>
mpc.baseMVA = 100;
%% bus data																		
%	bus_i	type	Pd	Qd	Gs	Bs	area	Vm	Va	baseKV	zone	Vmax	Vmin			
mpc.bus = [
    1	3	0	0	0	0	1	1.05000000000000	0	230	1	1.05000000000000	1
    2	2	0	0	0	0	1	1.05000000000000	0	230	1	1.05000000000000	1
    % 3	1	50*Set_Eload(ceil((tau*t)/(6*60))+1,1)	0	0	0	1	1.07000000000000	0	230	1	1.07000000000000	1
    % 4	1	50*Set_Eload(ceil((tau*t)/(6*60))+1,1)	0	0	0	1	1	0	230	1	1.04000000000000	0.980000000000000
    % 5	1	50*Set_Eload(ceil((tau*t)/(6*60))+1,1)	0	0	0	1	1	0	230	1	1.04000000000000	0.980000000000000
    3	1	50	0	0	0	1	1.07000000000000	0	230	1	1.07000000000000	1
    4	1	50	0	0	0	1	1	0	230	1	1.04000000000000	0.980000000000000
    5	1	50	0	0	0	1	1	0	230	1	1.04000000000000	0.980000000000000
    6	2	0	0	0	0	1	1	0	230	1	1.04000000000000	0.980000000000000
];

%% branch data																		
%	fbus	tbus	r	x	b	rateA	rateB	rateC	ratio	angle	status	angmin	angmax					
mpc.branch = [
    1	2	0	0.170000000000000	0	200	200	200	0	0	1	-360	360
    1	4	0	0.258000000000000	0	200	100	100	0	0	1	-360	360
    2	3	0	0.197000000000000	0	200	100	100	0	0	1	-360	360
    2	4	0	0.0180000000000000	0	200	100	100	0	0	1	-360	360
    3	6	0	0.0370000000000000	0	800	100	100	0	0	1	-360	360
    4	5	0	0.0370000000000000	0	200	100	100	0	0	1	-360	360
    5	6	0	0.140000000000000	0	200	100	100	0	0	1	-360	360
];	
mpc.branch(:,4) = mpc.branch(:,4)*5;
%% generator data(here, status=1 means this gen is a CHP unit, status=2 means this gen is a thermal unit)																		
%	bus	Pg	Qg	Qmax	Qmin	Vg	mBase	status	Pmax	Pmin	Pc1	Pc2	Qc1min	Qc1max	Qc2min	Qc2max	ramp_agc	ramp_10
mpc.gen = [
    1	0	0	200	-80	1.05000000000000	100	4	200	50	0	0	0	0	0	0	0.833333333000000	0	0	0	0	4	4	1
    2	30	0	70	-40	1.05000000000000	100	4	200	10	0	0	0	0	0	0	0.666666667000000	0	0	0	0	3	2	1
    6	abs(P_chp0_hslack)	0	70	-40	1.05000000000000	100	4	200	10	0	0	0	0	0	0	0.666666667000000	0	0	0	0	3	2	1
];

if (EPS_contingency_list~=0) && (t>=t_eps_contingency)
    switch EPS_contingency_list
        case 0
            % none
        case 1
            mpc.branch(1,:) = [];
        case 2
            mpc.branch(2,:) = [];
        case 3
            mpc.branch(3,:) = [];
        case 4
            mpc.branch(4,:) = [];
        case 5
            mpc.branch(5,:) = [];
        case 6
            mpc.branch(6,:) = [];
        case 7 
            % G1
            mpc.gen(1,:) = [];
            mpc.bus(1,:) = [];
            keepRows_branch = true(size(mpc.branch, 1), 1);
            keepRows_branch([1 2]) = false;
            mpc.branch = mpc.branch(keepRows_branch, :);
            mpc.bus(1,2) = 3;
        case 8
            % G2
            mpc.gen(2,:) = [];
            mpc.bus(2,:) = [];
            keepRows_branch = true(size(mpc.branch, 1), 1);
            keepRows_branch([1 3 4]) = false;
            mpc.branch = mpc.branch(keepRows_branch, :);
        case 9
            % G6 CHP
            mpc.gen(3,:) = [];
            mpc.bus(6,:) = [];
            keepRows_branch = true(size(mpc.branch, 1), 1);
            keepRows_branch([5 7]) = false;
            mpc.branch = mpc.branch(keepRows_branch, :);
        otherwise
            error('Invalid EPS_contingency_list')
    end
end
