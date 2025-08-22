function mpc = EPSdata
global EPS_contingency_list t tau t_eps_contingency P_CHP; %#ok<*GVMIS>

mpc.baseMVA = 100;

busdata = readmatrix('E:\项目\02 吉林国重\00 算例系统\Standard_case.xlsx', 'Sheet', 'EPS bus'); 
branchdata = readmatrix('E:\项目\02 吉林国重\00 算例系统\Standard_case.xlsx', 'Sheet', 'EPS branch');
gendata = readmatrix('E:\项目\02 吉林国重\00 算例系统\Standard_case.xlsx', 'Sheet', 'EPS gen');
eloaddata = readmatrix('E:\项目\02 吉林国重\00 算例系统\Standard_case.xlsx', 'Sheet', 'EPS load-1 24');

%% bus data																		
%	bus_i	type	Pd	Qd	Gs	Bs	area	Vm	Va	baseKV	zone	Vmax	Vmin	
mpc.bus = busdata(:,1:13);
for i = 1:length(eloaddata)
    mpc.bus(eloaddata(1,i),3) = eloaddata(ceil(t*tau/3600)+1,i)*50;
end

%% branch data																		
%	fbus	tbus	r	x	b	rateA	rateB	rateC	ratio	angle	status	angmin	angmax	
mpc.branch = branchdata(:,1:13);

%% generator data(here, status=1 means this gen is a CHP unit, status=2 means this gen is a thermal unit)																		
%	bus	Pg	Qg	Qmax	Qmin	Vg	mBase	status	Pmax	Pmin	Pc1	Pc2	Qc1min	Qc1max	Qc2min	Qc2max	ramp_agc	ramp_10
mpc.gen = gendata(:,1:18);
mpc.gen(27,2) = abs(P_CHP);

% if (EPS_contingency_list~=0) && (t>=t_eps_contingency)
%     switch EPS_contingency_list
%         case 0
%             % none
%         case 1
%             mpc.branch(1,:) = [];
%         case 2
%             mpc.branch(2,:) = [];
%         case 3
%             mpc.branch(3,:) = [];
%         case 4
%             mpc.branch(4,:) = [];
%         case 5
%             mpc.branch(5,:) = [];
%         case 6
%             mpc.branch(6,:) = [];
%         otherwise
%             error('Invalid EPS_contingency_list')
%     end
% end



