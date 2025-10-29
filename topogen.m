% Aqui separe la parte de generacion de topos (copy del archivo anterior de topos)

clear; 
clc; 
close all; 

rng(123);                             
N = 40;                               
lambda = 0.10;                        
K = 100;                              

fprintf('Iniciando generacion de %d topologias (desde topogen.m)...\n', K);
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

rng_state = rng;

%% Guardado del Dataset
nombre_archivo = 'dataset_topologias.mat';
% Esto se manda a routingovelaps.m
save(nombre_archivo, 'topos', 'N', 'lambda', 'K', 'rng_state');

fprintf('--------------------------------------------------\n');
fprintf('¡Éxito! Topologias en el archivo:\n%s\n', K, nombre_archivo);
fprintf('--------------------------------------------------\n');

function topo = generateOneTopology(N, lambda)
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

    % Guarda la información en la estructura
    topo.G = G;
    topo.gateway = []; 
    topo.N = N;
    topo.lambda_param = lambda;
    topo.connectivity = connectivity_pct;
    topo.nodeLambda = lambdas;
end