% /*
%  * @Descripttion: 
%  * @version: 
%  * @Author: Ke Wang
%  * @Date: 2024-10-28 18:58:11
%  * @LastEditors: Ke Wang
%  * @LastEditTime: 2024-10-28 18:58:20
%  */
clear;clc;
global EPS_contingency_list t t_eps_contingency; %#ok<GVMIS>
EPS_contingency_list = input('EPS Contingency List:');
t_eps_contingency = 10;

if EPS_contingency_list == 1 || EPS_contingency_list == 4 || EPS_contingency_list == 6
    % Island ES
    groups = find_islands(EPSdata);
    mpc_1 = extract_islands(EPSdata,groups,1);
    mpc_2 = extract_islands(EPSdata,groups,2);
    [baseMVA1,bus1,gen1,branch1,success1,et1] = runpf(mpc_1);
    [baseMVA2,bus2,gen2,branch2,success2,et2] = runpf(mpc_2);
    for k = 1:length(bus1(:,1))
        U(bus1(k,1)) =  bus1(k,8);
        cita(bus1(k,1)) = bus1(k,9);
    end
    for k = 1:length(bus2(:,1))
        U(bus2(k,1)) =  bus2(k,8);
        cita(bus2(k,1)) = bus2(k,9);
    end
    nbus = length(bus1(:,1)) + length(bus2(:,1));

    for k = 1:length(branch1(:,1))
        S(branch1(k,1),branch1(k,2)) = abs(branch1(k,14)+1i*branch1(k,15));
        S(branch1(k,2),branch1(k,1)) = abs(branch1(k,16)+1i*branch1(k,17));
    end
    for k = 1:length(branch2(:,1))
        S(branch2(k,1),branch2(k,2)) = abs(branch2(k,14)+1i*branch2(k,15));
        S(branch2(k,2),branch2(k,1)) = abs(branch2(k,16)+1i*branch2(k,17));
    end
else
    [baseMVA,bus,gen,branch,success,et] = runpf(EPSdata);
    U = bus(:,8); cita = bus(:,9); S = zeros(length(branch(:,1)));
    for k = 1:length(branch(:,1))
        S(branch(k,1),branch(k,2)) = abs(branch(k,14)+1i*branch(k,15));
        S(branch(k,2),branch(k,1)) = abs(branch(k,16)+1i*branch(k,17));
    end
    nbus = length(bus(:,1));
end

%% PI
% PIv
Ubaset = 1.03; dU = 0.0515;
PIv = 0;
for i = 1:nbus
    PIv = PIv + ((U(i)-Ubaset)/dU)^2;
end

% PIss
Smax = 200;
PIs = 0;
if EPS_contingency_list == 1 || EPS_contingency_list == 4 || EPS_contingency_list == 6
    for k = 1:length(branch1(:,1))
        PIs = PIs + (S(branch1(k,1),branch1(k,2))/Smax)^2;
    end
    for k = 1:length(branch2(:,1))
        PIs = PIs + (S(branch2(k,1),branch2(k,2))/Smax)^2;
    end
else
    for k = 1:length(branch(:,1))
        PIs = PIs + (S(branch(k,1),branch(k,2))/Smax)^2;
    end
end

