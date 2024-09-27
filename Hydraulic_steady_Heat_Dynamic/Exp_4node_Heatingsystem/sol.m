clear;clc;close all;
Heat_data;Init_data;

Ah0=Ah;
for t = 1:N
    tic
%     for k = 1:nnodes-1
%         Phi(k,1) = Phid(k)*Load_rate(ceil(t/15),k);
%     end
    thermal_err = 1;
    while thermal_err>1e-3
        v = m./s/rho;
        r = C.*m.*lamda;
        omega1 = 2.*r.*h;
        omega2 =  2.*r.*v.*tau;
        omega3 = v.*h.*tau;
        miu1 = (omega1+omega2-omega3)./(omega1+omega2+omega3);
        miu2 = (-omega1+omega2-omega3)./(omega1+omega2+omega3);
        miu3 = (omega1-omega2-omega3)./(omega1+omega2+omega3);

        % ft1
        dfts1 = cell(npipes,1);
        dftr1 = cell(npipes,1);
        for k = 1:npipes
            dfts1{k} = zeros(M(k),1);
            dftr1{k} = zeros(M(k),1);
        end 
        for k = 1:npipes
            for i = 1:M(k)
                % ---------- Centered Implicit ---------- %
                dfts1{k}(i) = Pipe_Ts{k}(i+1,t+1) - miu1(k)*Pipe_Ts{k}(i,t) -...
                    miu2(k)*Pipe_Ts{k}(i,t+1) - miu3(k)*Pipe_Ts{k}(i+1,t);
                dftr1{k}(i) = Pipe_Tr{k}(i+1,t+1) - miu1(k)*Pipe_Tr{k}(i,t) -...
                    miu2(k)*Pipe_Tr{k}(i,t+1) - miu3(k)*Pipe_Tr{k}(i+1,t);
            end
        end
        fts1 = vercat(dfts1{:});
        ftr1 = vercat(dftr1{:});
        ft1 = [fts1;ftr1];

        % Jft1Ts Jft1Tr
        Pipe_Jfts1Ts = cell(npipes,1); Pipe_Jfts1Tr = cell(npipes,1);
        Pipe_Jftr1Ts = cell(npipes,1); Pipe_Jftr1Tr = cell(npipes,1);
        for k =1:npipes
            for i = 1:M(k)
                % ---------- Centered Implicit ---------- %
                Pipe_Jfts1Ts{k}(i,i) = -miu2(k);
                Pipe_Jfts1Ts{k}(i,i+1) = 1;
                Pipe_Jftr1Tr{k}(i,i) = -miu2(k);
                Pipe_Jftr1Tr{k}(i,i+1) = 1;
            end
        end
        Jft1Ts = [blkdiag(Pipe_Jfts1Ts{:}); zeros(N_piece,N_piece+npipes)];
        Jft1Tr = [zeros(N_piece,N_piece+npipes); blkdiag(Pipe_Jftr1Tr{:})];

        % ft2


        % Jft2Tns Jft2Tnr


        d_thermal = [ft1;ft2;ft3;ft4;ft5];
        J_thermal = [zeros(2*N_piece,nsources+nloads) zeros(2*N_piece,nnodes) zeros(2*N_piece,nnodes) Jft1Ts Jft1Tr;
                    zeros(2*npipes,nsources+nloads) Jft2Tns Jft2Tnr Jft2Ts Jft2Tr;
                    Jft3phin Jft3Tns Jft3Tnr zeros(nnodes-nconnects,N_piece+npipes) zeros(nnodes-nconnects,N_piece+npipes) ;
                    zeros(nnodes+nconnects,nsources+nloads) Jft4Tns Jft4Tnr Jft4Ts Jft4Tr;
                    Jft5phin Jft5Tns zeros(nnodes-nconnects,nnodes) zeros(nnodes-nconnects,N_piece+npipes) zeros(nnodes-nconnects,N_piece+npipes)];
        delta_X_thermal = -J_thermal\d_thermal;
        thermal_error = max(abs(d_thermal));



    end
end
