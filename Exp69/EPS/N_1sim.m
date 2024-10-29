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


N = 20;
for t = 1:N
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
        
    elseif EPS_contingency_list == 8 || EPS_contingency_list == 22 || EPS_contingency_list == 23
        [baseMVA,bus,gen,branch,success,et] = runpf(Electricity_Data);
        U = bus(:,8); cita = bus(:,9); S = zeros(length(branch(:,1)));
        for k = 1:length(branch(:,1))
            S(branch(k,1),branch(k,2)) = abs(branch(k,14)+1i*branch(k,15));
            S(branch(k,2),branch(k,1)) = abs(branch(k,16)+1i*branch(k,17));
        end
        nbus = length(bus(:,1));
    end
end

%% PI
% PIv
Ubaset = 1.05; dU = 0.05;
PIv = 0;
for i = 1:length(U)
    PIv = PIv + ((U(i)-Ubaset)/dU)^2;
end

% PIss
Smax = 500;
PIs = 0;
for i = 1:length(U)
    for j = 1:length(U)
        PIs = PIs + (S(i,j)/Smax)^2;
    end
end
