% /*
%  * @Descripttion: 
%  * @version: 
%  * @Author: Ke Wang
%  * @Date: 2024-10-13 16:02:38
%  * @LastEditors: Ke Wang
%  * @LastEditTime: 2024-10-13 16:02:52
%  */

clear;clc;close all;
DHSdata;Init_data;
fprintf(' ======================================== \n');
fprintf(' 1. Euler Implicit scheme\n 2. Central Implicit scheme\n 3. Method of characteristics scheme\n 4. MacCormark scheme\n');
scheme = input('Selected Scheme:\n');
fprintf(' ======================================== \n');

for t = 1:N
    %% HSS + DHS
    thermal_err = 1;
    hydraulic_err = 1;
    while thermal_err>1e-3
        %% Numerical methods parameters
        v = Pipe_M(:,t+1)'./s./rho;
        r = C*Pipe_M(:,t+1)'.*lamda;

        switch scheme
            case 1
                % EIS
                EIS_miu1 = r.*v.*tau./(r.*h + r.*v.*tau + v.*h.*tau);
                EIS_miu2 = r.*h./(r.*h + r.*v.*tau + v.*h.*tau);
            case 2
                % CIS
                CIS_miu1 = (2*r.*h + 2*r.*v.*tau - v.*h.*tau)./(2*r.*h + 2*r.*v.*tau + v.*h.*tau);
                CIS_miu2 = (-2*r.*h + 2*r.*v.*tau - v.*h.*tau)./(2*r.*h + 2*r.*v.*tau + v.*h.*tau);
                CIS_miu3 = (2*r.*h - 2*r.*v.*tau - v.*h.*tau)./(2*r.*h + 2*r.*v.*tau + v.*h.*tau);
            case 3
                % MOC
                MOC_miu = (2*r-h)./(2*r+h);
            case 4
                % MCS
                MCS_miu1 = v.*tau./h;
                MCS_miu2 = v./(C*Pipe_M(:,t)'.*lamda);
                Pipe_Ts_pred = cell(npipes,1);
                Pipe_Tr_pred = cell(npipes,1);
                for k = 1:npipes
                    Pipe_Ts_pred{k} = zeros(M(k)+1,N+1);
                    Pipe_Tr_pred{k} = zeros(M(k)+1,N+1);
                end
        end

        %% fh
        % fh1
        dfhs1 = cell(npipes,1);
        dfhr1 = cell(npipes,1);
        for k = 1:npipes
            dfhs1{k} = zeros(M(k),1);
            dfhr1{k} = zeros(M(k),1);
        end 
        for k = 1:npipes
            switch scheme
                case 1
                    % EIS
                    for i = 1:M(k)
                        dfhs1{k}(i) = Pipe_Ts{k}(i+1,t+1) - EIS_miu1(k)*Pipe_Ts{k}(i,t+1) - EIS_miu2(k)*Pipe_Ts{k}(i+1,t);
                        dfhr1{k}(i) = Pipe_Tr{k}(i+1,t+1) - EIS_miu1(k)*Pipe_Tr{k}(i,t+1) - EIS_miu2(k)*Pipe_Tr{k}(i+1,t);
                    end
                case 2
                    % CIS
                    for i = 1:M(k)
                        dfhs1{k}(i) = Pipe_Ts{k}(i+1,t+1) - CIS_miu1(k)*Pipe_Ts{k}(i,t) - CIS_miu2(k)*Pipe_Ts{k}(i,t+1) - CIS_miu3(k)*Pipe_Ts{k}(i+1,t);
                        dfhr1{k}(i) = Pipe_Tr{k}(i+1,t+1) - CIS_miu1(k)*Pipe_Tr{k}(i,t) - CIS_miu2(k)*Pipe_Tr{k}(i,t+1) - CIS_miu3(k)*Pipe_Tr{k}(i+1,t);
                    end
                case 3
                    % MOC
                    for i = 1:M(k)
                        dfhs1{k}(i) = Pipe_Ts{k}(i+1,t+1) - MOC_miu(k)*Pipe_Ts{k}(i,t);
                        dfhr1{k}(i) = Pipe_Tr{k}(i+1,t+1) - MOC_miu(k)*Pipe_Tr{k}(i,t);
                    end
                case 4
                    % MCS
                    for i = 2:M(k)+1
                        Pipe_Ts_pred{k}(i,t) = Pipe_Ts{k}(i,t) - MCS_miu1(k)*(Pipe_Ts{k}(i,t)-Pipe_Ts{k}(i-1,t)) - MCS_miu2(k)*Pipe_Ts{k}(i,t);
                        Pipe_Tr_pred{k}(i,t) = Pipe_Tr{k}(i,t) - MCS_miu1(k)*(Pipe_Tr{k}(i,t)-Pipe_Tr{k}(i-1,t)) - MCS_miu2(k)*Pipe_Tr{k}(i,t);
                    end
                    for i = 1:M(k)
                        dfhs1{k}(i) = Pipe_Ts{k}(i,t+1) - 0.5*(Pipe_Ts{k}(i,t)+Pipe_Ts_pred{k}(i,t)) + 0.5*MCS_miu1(k)*(Pipe_Ts_pred{k}(i+1,t)-Pipe_Ts_pred{k}(i,t)) - 0.5*MCS_miu2(k)*Pipe_Ts_pred{k}(i,t);
                        dfhr1{k}(i) = Pipe_Tr{k}(i,t+1) - 0.5*(Pipe_Tr{k}(i,t)+Pipe_Tr_pred{k}(i,t)) + 0.5*MCS_miu1(k)*(Pipe_Tr_pred{k}(i+1,t)-Pipe_Tr_pred{k}(i,t)) - 0.5*MCS_miu2(k)*Pipe_Tr_pred{k}(i,t);
                    end
            end  
        end
        fhs1 = vertcat(dfhs1{:});
        fhr1 = vertcat(dfhr1{:});
        fh1 = [fhs1;fhr1];

        % Jfh1Ts Jfh1Tr
        Pipe_Jfhs1Ts = cell(npipes,1);
        Pipe_Jfhr1Tr = cell(npipes,1);
        for k = 1:npipes
            Pipe_Jfhs1Ts{k} = zeros(M(k),M(k)+1);
            Pipe_Jfhr1Tr{k} = zeros(M(k),M(k)+1);
        end

        for k = 1:npipes
            switch scheme
                case 1
                    % EIS
                    for i = 1:M(k)
                        Pipe_Jfhs1Ts{k}(i,i) = - EIS_miu1(k); Pipe_Jfhs1Ts{k}(i,i+1) = 1;
                        Pipe_Jfhr1Tr{k}(i,i) = - EIS_miu1(k); Pipe_Jfhr1Tr{k}(i,i+1) = 1;
                    end
                case 2
                    % CIS
                    for i = 1:M(k)
                        Pipe_Jfhs1Ts{k}(i,i) = - CIS_miu2(k); Pipe_Jfhs1Ts{k}(i,i+1) = 1;
                        Pipe_Jfhr1Tr{k}(i,i) = - CIS_miu2(k); Pipe_Jfhr1Tr{k}(i,i+1) = 1;
                    end
                case 3
                    % MOC
                    for i = 1:M(k)
                        Pipe_Jfhs1Ts{k}(i,i+1) = 1;
                        Pipe_Jfhr1Tr{k}(i,i+1) = 1;
                    end
                case 4
                    % MCS
                    for i = 1:M(k)
                        Pipe_Jfhs1Ts{k}(i,i) = 1;
                        Pipe_Jfhr1Tr{k}(i,i) = 1;
                    end
            end
        end
        Jft1Ts = [blkdiag(Pipe_Jfts1Ts{:}); zeros(N_piece,N_piece+npipes)];
        Jft1Tr = [zeros(N_piece,N_piece+npipes); blkdiag(Pipe_Jftr1Tr{:})];

        % fh2
        dfhs2 = cell(npipes,1); dfhr2 = cell(npipes,1);
        for k = 1:npipes
            node2pipe = find(Ah(:,k) == -1); % supply
            pipe2node = find(Ah(:,k) == 1); % return
            dfhs2{k} = Pipe_Ts{k}(1,t+1) - Node_Ts{node2pipe}(t+1); % supply
            dfhr2{k} = Pipe_Tr{k}(1,t+1) - Node_Tr{pipe2node}(t+1); % return
        end
        fhs2 = vertcat(dfhs2{:}); fhr2 = vertcat(dfhr2{:});
        fh2 = [fhs2;fhr2];

        % Jft2Tns Jft2Tnr Jft2Ts Jft2Tr
        Pipe_Jfts2Tns = cell(npipes,1); Pipe_Jfts2Tnr = cell(npipes,1);
        Pipe_Jftr2Tns = cell(npipes,1); Pipe_Jftr2Tnr = cell(npipes,1);
        Pipe_Jfts2Ts = cell(npipes,1); Pipe_Jfts2Tr = cell(npipes,1);
        Pipe_Jftr2Ts = cell(npipes,1); Pipe_Jftr2Tr = cell(npipes,1);
        for k = 1:npipes
            Pipe_Jfts2Tns{k} = zeros(1,nnodes);
            Pipe_Jfts2Tnr{k} = zeros(1,nnodes);
            Pipe_Jftr2Tns{k} = zeros(1,nnodes);
            Pipe_Jftr2Tnr{k} = zeros(1,nnodes);
            Pipe_Jfts2Ts{k} = zeros(1,M(k)+1);
            Pipe_Jfts2Tr{k} = zeros(1,M(k)+1);
            Pipe_Jftr2Ts{k} = zeros(1,M(k)+1);
            Pipe_Jftr2Tr{k} = zeros(1,M(k)+1);
        end
        
        for k = 1:npipes
            node2pipe = find(Ah(:,k) == -1); % supply
            pipe2node = find(Ah(:,k) == 1); % return
            Pipe_Jfts2Ts{k}(1) = 1;
            Pipe_Jftr2Tr{k}(1) = 1;
            Pipe_Jfts2Tns{k}(node2pipe) = -1;
            Pipe_Jftr2Tnr{k}(pipe2node) = -1;
        end 

        Jfts2Tns = vertcat(Pipe_Jfts2Tns{:});
        Jftr2Tns = vertcat(Pipe_Jftr2Tns{:});
        Jft2Tns = [Jfts2Tns;Jftr2Tns];

        Jfts2Tnr = vertcat(Pipe_Jfts2Tnr{:});
        Jftr2Tnr = vertcat(Pipe_Jftr2Tnr{:});
        Jft2Tnr = [Jfts2Tnr;Jftr2Tnr];

        Jfts2Ts = blkdiag(Pipe_Jfts2Ts{:});
        Jftr2Ts = blkdiag(Pipe_Jftr2Ts{:});
        Jft2Ts = [Jfts2Ts;Jftr2Ts];

        Jfts2Tr = blkdiag(Pipe_Jfts2Tr{:});
        Jftr2Tr = blkdiag(Pipe_Jftr2Tr{:});
        Jft2Tr = [Jfts2Tr;Jftr2Tr];




        
    end
end

