% /*
%  * @Descripttion: 
%  * @version: 
%  * @Author: Ke Wang
%  * @Date: 2024-10-11 16:41:13
%  * @LastEditors: Ke Wang
%  * @LastEditTime: 2024-10-11 16:41:30
%  */
clear;clc;
global EPS_contingency_list t t_eps_contingency; %#ok<GVMIS>
EPS_contingency_list = input('EPS Contingency List:');
t_eps_contingency = 10;

for t = 1:20
    %% EPS sim
    [baseMVA,bus,gen,branch,success,et] = runpf(EPSdata);
    U = bus(:,8); cita = bus(:,9); S = zeros(length(branch(:,1)));
    for k = 1:length(branch(:,1))
        S(branch(k,1),branch(k,2)) = abs(branch(k,14)+1i*branch(k,15));
        S(branch(k,2),branch(k,1)) = abs(branch(k,16)+1i*branch(k,17));
    end
    nbus = length(bus(:,1));
    St{t} = S;
    Ut{t} = U;
end

%% PI Analysis 
% PIu
Ubaset = 1.05; dU = 0.05;
PIv = 0;
for t = 1:N
    for i = 1:nbus
        PIv = PIv + ((Ut{i}(t)-Ubaset)/dU)^2;
    end
end

% PIss
Smax = 80;
PIs = 0;
for t = 1:N
    for i = 1:nbus
        for j = 1:nbus
            PIs = PIs + (St{t}(i,j)/Smax)^2;
        end
    end
end
