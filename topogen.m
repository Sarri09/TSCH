% -----------------------------------------------------------------
% SCRIPT: topogen.m (VERSIÓN FINAL)
% -----------------------------------------------------------------
% Genera K topologías usando N y lambda FIJOS (N=40, L=0.10)
% y la función 'generateOneTopology' basada en 'sprand'.
% Guarda el estado del RNG para reproducibilidad total.
% -----------------------------------------------------------------

clear; 
clc; 
close all; 

%% Parámetros de Simulación (Fijos, según la "fuente de verdad")
rng(123);                             % Fija la semilla para reproducibilidad
N = 40;                               % Número de nodos FIJO
lambda = 0.10;                        % Densidad FIJA
K = 100;                              % Número de topologías

fprintf('Iniciando generación de %d topologías (desde topogen.m)...\n', K);
fprintf('Parámetros FIJOS: N=%d, lambda=%f\n', N, lambda);

%% Generación de Topologías
topos = cell(1, K); 
for i = 1:K
    % Llama a la función local (versión sprand)
    topos{i} = generateOneTopology(N, lambda);
    
    if mod(i, 10) == 0
        fprintf('... topología %d/%d generada.\n', i, K);
    end
end

%% Guardar el estado del RNG
% Esto es crucial para que 'spectralcluster' en el siguiente
% script se comporte de forma idéntica.
rng_state = rng;

%% Guardado del Dataset
nombre_archivo = 'dataset_topologias.mat';
% Guardamos las topologías, los parámetros y el estado del RNG
save(nombre_archivo, 'topos', 'N', 'lambda', 'K', 'rng_state');

fprintf('--------------------------------------------------\n');
fprintf('¡Éxito! Se guardaron %d topologías en el archivo:\n%s\n', K, nombre_archivo);
fprintf('--------------------------------------------------\n');


%% -----------------------------------------------------------------
%  FUNCIONES AUXILIARES (¡AHORA SÍ, LA VERSIÓN 'sprand'!)
%  -----------------------------------------------------------------

function topo = generateOneTopology(N, lambda)
    % (Función textual de la "fuente de verdad")
    while true
        U = sprand(N, N, lambda);
        U = triu(U, 1);                 
        A = spones(U);          
        A = A + A.';             
        G = graph(A);                   
        bins = conncomp(G);             
        if numel(unique(bins))==1
            break
        end
    end
    
    % metrica de reachability
    reachCounts = zeros(1,N);
    for v = 1:N
        D = distances(G, v);                          
        reachCounts(v) = sum(isfinite(D)) - 1;
    end
    
    lambdas = reachCounts / (N-1);
    connectivity_pct = mean(lambdas);

    % Guardamos la información en la estructura
    topo.G = G;
    topo.gateway = []; 
    topo.N = N;
    topo.lambda_param = lambda;
    topo.connectivity = connectivity_pct;
    topo.nodeLambda = lambdas;
end