%clear;clc;close all;

% Group members: [Full name 1], [Full name 2], [Full name 3]

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% The indexing of each node is as following:

% (y direction)

%  j=ny   ______________________________________________   upper wall
%  j=ny-1 |_______|_______|_______|_______|_______|_______|
%    .    |_______|_______|_______|_______|_______|_______|
%  j=mid  |- - - -|- - - -|- - - -|- - - -|- - - -|- - - -|   centreline
%    .    |_______|_______|_______|_______|_______|_______|
%  j=2    |_______|_______|_______|_______|_______|_______|
%  j=1    |_______|_______|_______|_______|_______|_______|   lower wall
%       i=1      i=2     i=3   .......  i=nx-2  i=nx-1   i=nx
%     (inlet)                                          (outlet)
%                                                    (x direction)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Choose which tasks to run
run_T1 = false;
run_T2 = false;
run_T3 = false;
run_T4 = true;
run_T5 = false;

% Choices from T2 and T3 (set these by hand once decided)
Nx_chosen = 200;
dt_chosen = 0.000625;   % fill in after T3

%=============================T1==============================
if run_T1
    %% T1: Test run: Pe = 1, 50 x 10 grid, dt = 0.005, omega = 1
    res = run_sim(50, 0.005, 1, 1.0);

    fprintf('Run time        = %.3f s\n', res.run_time);
    fprintf('Mass remaining  = %.4f\n', res.M_frac(end));
    fprintf('Peak at t=0.25  = %.4f\n', max(res.C_025(:)));
end


%=============================T2==============================
if run_T2
    %% T2 Part 1 (A): Run the three smaller grids
    T2{1} = run_sim(50,  0.005, 1, 1.0);   % grid 50 x 10,  h = 0.1
    T2{2} = run_sim(100, 0.005, 1, 1.0);   % grid 100 x 20, h = 0.05
    T2{3} = run_sim(200, 0.005, 1, 1.0);   % grid 200 x 40, h = 0.025

    %% T2 Part 1 (B): Run the finest grid (slow)
    T2{4} = run_sim(400, 0.005, 1, 1.0);   % grid 400 x 80, h = 0.0125

    %% T2 Part 2: Relative difference between successive grids (equation 14)
    E_grid = zeros(3,1);   % relative difference (%) for each grid pair
    h_pair = zeros(3,1);   % grid spacing of the FINER grid in each pair

    for k = 1:3

        % Centreline profile at t* = 0.25 on the coarser grid
        C_coarse = T2{k}.C_025(T2{k}.j_mid, :);

        % Centreline profile on the finer grid, taking every second node
        % so it lines up with the coarse grid's x positions
        C_fine = T2{k+1}.C_025(T2{k+1}.j_mid, 1:2:end);

        % Equation (14)
        E_grid(k) = sum(abs(C_fine - C_coarse)) / sum(abs(C_fine)) * 100;

        % The brief asks to plot E against the finer grid's spacing
        h_pair(k) = T2{k+1}.h;

    end

    %% T2 Part 3: Grid spacing and computational time for all four grids

    h_grid    = zeros(4,1);   % grid spacing of each grid
    time_grid = zeros(4,1);   % run time to reach t* = 1 (seconds)

    for k = 1:4
        h_grid(k)    = T2{k}.h;
        time_grid(k) = T2{k}.run_time;
    end

    %% T2 Part 4: Display results for discussion
    disp('T2: Relative difference between successive grids')
    disp(table(h_pair, E_grid, 'VariableNames', {'h_finer', 'E_percent'}))

    disp('T2: Computational time for each grid')
    disp(table(h_grid, time_grid, 'VariableNames', {'h', 'run_time_s'}))
end


%============================T3================================

%% T3: Time step sensitivity
if run_T3

    %% T3 Part 1: Run the simulation with four time steps
    % Only dt changes; the grid is the one chosen in T2.

    T3{1} = run_sim(Nx_chosen, 0.005,    1, 1.0);   % dt = 0.005    (200 steps)
    T3{2} = run_sim(Nx_chosen, 0.0025,   1, 1.0);   % dt = 0.0025   (400 steps)
    T3{3} = run_sim(Nx_chosen, 0.00125,  1, 1.0);   % dt = 0.00125  (800 steps)
    T3{4} = run_sim(Nx_chosen, 0.000625, 1, 1.0);   % dt = 0.000625 (1600 steps) - reference

    %% T3 Part 2: Relative difference against the reference time step (equation 15)

    dt_list = [0.005; 0.0025; 0.00125; 0.000625];

    % Reference centreline profile at t* = 0.25 (smallest time step)
    C_ref = T3{4}.C_025(T3{4}.j_mid, :);

    E_time = zeros(3,1);   % relative difference (%) for the three larger time steps

    for k = 1:3

        % Centreline profile at t* = 0.25 for this time step
        C_k = T3{k}.C_025(T3{k}.j_mid, :);

        % Equation (15)
        E_time(k) = sum(abs(C_k - C_ref)) / sum(abs(C_ref)) * 100;

    end
    
    %% T3 Part 3: Computational time for all four time steps

    time_dt = zeros(4,1);   % run time to reach t* = 1 (seconds)

    for k = 1:4
        time_dt(k) = T3{k}.run_time;
    end

        %% T3 Part 4: Display results for discussion

    disp('T3: Relative difference against the reference time step')
    disp(table(dt_list(1:3), E_time, 'VariableNames', {'dt', 'E_time_percent'}))

    disp('T3: Computational time for each time step')
    disp(table(dt_list, time_dt, 'VariableNames', {'dt', 'run_time_s'}))

end


%==============================T4==============================
%% T4: Influence of the Peclet number
if run_T4

    % Grid and time step are the ones chosen in T2 and T3.
    % Only Pe changes, so any difference between runs is physical.

    T4{1} = run_sim(Nx_chosen, dt_chosen, 1,  1.0);   % Pe = 1
    T4{2} = run_sim(Nx_chosen, dt_chosen, 5,  1.0);   % Pe = 5
    T4{3} = run_sim(Nx_chosen, dt_chosen, 10, 1.0);   % Pe = 10

    % ---------- Display results ----------
    Pe_list = [1 5 10];

    for p = 1:3

        % Centreline profiles at each time
        C1 = T4{p}.C_025(T4{p}.j_mid, :);
        C2 = T4{p}.C_050(T4{p}.j_mid, :);
        C3 = T4{p}.C_100(T4{p}.j_mid, :);

        % Peak value and its position along the centreline
        [peak1, i1] = max(C1);
        [peak2, i2] = max(C2);
        [peak3, i3] = max(C3);

        % Fraction of solute remaining (+1 because M_frac(1) is t = 0)
        M1 = T4{p}.M_frac(round(0.25/dt_chosen) + 1);
        M2 = T4{p}.M_frac(round(0.50/dt_chosen) + 1);
        M3 = T4{p}.M_frac(end);

        fprintf('\nPe = %d\n', Pe_list(p));
        fprintf('               t = 0.25   t = 0.50   t = 1.00\n');
        fprintf('Peak C         %8.4f   %8.4f   %8.4f\n', peak1, peak2, peak3);
        fprintf('x of peak      %8.3f   %8.3f   %8.3f\n', T4{p}.x(i1), T4{p}.x(i2), T4{p}.x(i3));
        fprintf('M/M0           %8.4f   %8.4f   %8.4f\n', M1, M2, M3);

    end

end








%% ===================== Local functions =====================

function res = run_sim(Nx, dt, Pe, omega)
% RUN_SIM  Solves the 2D transient advection-diffusion equation
%          using fully implicit backward Euler and Gauss-Seidel.
%
% Inputs:  Nx    - number of intervals in x (Ny = Nx/5)
%          dt    - dimensionless time step
%          Pe    - Peclet number
%          omega - relaxation factor
%
% Output:  res   - structure containing the results

    %% Specify necessary parameters

    % Specify the dimensionless length and width of the channel
    Lx = 5;
    Ly = 1;

    % Number of intervals in y chosen so the cells are square
    Ny = Nx/5;

    % Compute the number of nodes in x and y directions
    nx = Nx + 1;
    ny = Ny + 1;

    % Compute the grid spacing (square cells, dx = dy = h)
    h = Lx/Nx;

    % Specify the final time and compute the number of time steps
    t_end = 1.0;
    nt = round(t_end/dt);

    % Specify the convergence tolerance
    tol = 1e-6;

    %% Construct the grid and the velocity profile

    % Calculate the position of each node in the x and y directions
    x = linspace(0, Lx, nx)';
    y = linspace(-Ly/2, Ly/2, ny)';

    % Find the index of the centreline (y = 0)
    j_mid = Ny/2 + 1;

    % Calculate the dimensionless Poiseuille velocity at each row j
    % u*(y*) = 1.5 * Pe * (1 - 4 y*^2)
    u = 1.5*Pe*(1 - 4*y.^2);

    %% Specify the initial condition

    % Specify the centre and radius of the solute cloud
    xc = 0.9;
    yc = 0;
    R  = 0.2;

    % Initialise the concentration array (rows = y, columns = x)
    C = zeros(ny, nx);

    % Loop through every node and apply the circular cosine distribution
    for j = 1:ny
        for i = 1:nx
            % Radial distance from the centre of the cloud
            r = sqrt((x(i) - xc)^2 + (y(j) - yc)^2);

            if r <= R
                C(j,i) = 0.5*(1 + cos(pi*r/R));
            else
                C(j,i) = 0;
            end
        end
    end

    %% Compute the initial mass of solute (2D trapezoidal rule)

    % Specify the trapezoidal weights: 1/2 at the end points, 1 elsewhere
    wx = ones(nx,1);  wx(1) = 0.5;  wx(nx) = 0.5;
    wy = ones(ny,1);  wy(1) = 0.5;  wy(ny) = 0.5;

    % Sum the weighted concentrations over all nodes
    M0 = 0;
    for j = 1:ny
        for i = 1:nx
            M0 = M0 + wx(i)*wy(j)*C(j,i);
        end
    end
    M0 = M0*h*h;

    %% Compute the coefficients of the finite difference equation

    % Coefficients that are the same at every node
    aP = 1/dt + 4/h^2;
    aN = 1/h^2;
    aS = 1/h^2;

    % Coefficients that depend on the velocity in row j
    aE = 1/h^2 - u/(2*h);
    aW = 1/h^2 + u/(2*h);

    %% Preallocate arrays to store results

    % Time at each step (including t = 0)
    t = (0:nt)'*dt;

    % Fraction of solute remaining at each step
    M_frac = zeros(nt+1, 1);
    M_frac(1) = 1;

    % Number of Gauss-Seidel iterations at each time step
    iter_count = zeros(nt, 1);

    % Step numbers at which to save snapshots
    n_025 = round(0.25/dt);
    n_050 = round(0.50/dt);
    n_100 = round(1.00/dt);

    %% Time loop

    tic;   % start the timer

    for n = 1:nt

        % Store the concentration at the old time level
        C_old = C;

        % ---------------- Gauss-Seidel iteration ----------------
        error = 100;
        iterations = 0;

        while error > tol

            iterations = iterations + 1;

            % Store the values from the previous sweep for the convergence check
            C_prev = C;

            % Sweep through every node (skip i = 1: inlet stays at 0)
            for j = 1:ny
                for i = 2:nx

                    % Source term from the old time level
                    b = C_old(j,i)/dt;

                    % Choose the equation based on the node position
                    if i == nx && j == ny
                        % Top-right corner (ghosts east and north)
                        C_GS = (aW(j)*C(j,i-1) + aS*C(j-1,i) + b) / (aP - aE(j) - aN);

                    elseif i == nx && j == 1
                        % Bottom-right corner (ghosts east and south)
                        C_GS = (aW(j)*C(j,i-1) + aN*C(j+1,i) + b) / (aP - aE(j) - aS);

                    elseif i == nx
                        % Outlet (ghost east)
                        C_GS = (aW(j)*C(j,i-1) + aN*C(j+1,i) + aS*C(j-1,i) + b) / (aP - aE(j));

                    elseif j == ny
                        % Top wall (ghost north)
                        C_GS = (aE(j)*C(j,i+1) + aW(j)*C(j,i-1) + aS*C(j-1,i) + b) / (aP - aN);

                    elseif j == 1
                        % Bottom wall (ghost south)
                        C_GS = (aE(j)*C(j,i+1) + aW(j)*C(j,i-1) + aN*C(j+1,i) + b) / (aP - aS);

                    else
                        % Interior node
                        C_GS = (aE(j)*C(j,i+1) + aW(j)*C(j,i-1) + aN*C(j+1,i) + aS*C(j-1,i) + b) / aP;
                    end

                    % Apply the relaxation factor and update in place
                    C(j,i) = (1 - omega)*C(j,i) + omega*C_GS;

                end
            end

            % Relative convergence criterion, equation (13)
            error = max(abs(C(:) - C_prev(:))) / max(abs(C(:)));

        end
        % --------------------------------------------------------

        % Record the number of iterations for this time step
        iter_count(n) = iterations;

        % Compute the mass at this time step (trapezoidal rule)
        M = 0;
        for j = 1:ny
            for i = 1:nx
                M = M + wx(i)*wy(j)*C(j,i);
            end
        end
        M = M*h*h;
        M_frac(n+1) = M/M0;

        % Save snapshots of the concentration field at the required times
        if n == n_025
            C_025 = C;
        elseif n == n_050
            C_050 = C;
        elseif n == n_100
            C_100 = C;
        end

    end

    run_time = toc;   % stop the timer

    %% Pack the results into a structure
    res.x          = x;
    res.y          = y;
    res.h          = h;
    res.j_mid      = j_mid;
    res.t          = t;
    res.C_025      = C_025;
    res.C_050      = C_050;
    res.C_100      = C_100;
    res.M_frac     = M_frac;
    res.iter_count = iter_count;
    res.total_iter = sum(iter_count);
    res.run_time   = run_time;


    % Print progress every 10% of the run
        if mod(n, round(nt/10)) == 0
            fprintf('  Nx = %d, dt = %g, Pe = %g, omega = %g: %3.0f%% done\n', ...
                    Nx, dt, Pe, omega, 100*n/nt);
        end
end


