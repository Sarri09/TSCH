% -----------------------------------------------------------------
% SCRIPT: view_gateways.m (VERSIÓN FINAL)
% -----------------------------------------------------------------
% Carga los resultados de 'routingoverlaps.m' y
% 1. Muestra las 100 topologías con gateways en rojo.
% 2. Imprime en consola la salida idéntica a la original.
% -----------------------------------------------------------------

clear; 
clc; 
close all; % Cierra todas las figuras anteriores

%% Cargar el Dataset de Métricas
nombre_archivo = 'dataset_metricas_spectral_degree.mat';

if ~exist(nombre_archivo, 'file')
    fprintf('Error: No se encuentra el archivo "%s".\n', nombre_archivo);
    fprintf('Asegúrate de haber ejecutado "routingoverlaps.m" (Final) primero.\n');
    return; 
end

% Carga 'topos_procesados', 'K', 'N', 'lambda', ...
% 'all_avg_hops', 'all_overlaps', 'all_gateways', 'console_output'
load(nombre_archivo);

fprintf('Dataset de métricas cargado. Visualizando %d topologías...\n', K);
disp('--------------------------------------------------');
disp('ADVERTENCIA: Esto abrirá 100 ventanas de gráficos.');
disp('Presiona Enter para continuar...');
pause;
disp('--------------------------------------------------');

%% Iterar, imprimir en consola y mostrar gráficos

for i = 1:K
    % 1. Imprimir la salida guardada (YA CALCULADA)
    fprintf('%s\n', console_output{i});

    % 2. Extraer datos para el gráfico
    topo_actual = topos_procesados{i};
    G = topo_actual.G;
    gw = topo_actual.gateways;
    
    % 3. Crear la figura
    figure; 
    p = plot(G, 'Layout','force');       
    highlight(p, gw, 'NodeColor','red', 'MarkerSize',6);   
    title(sprintf('Topo %d (N=%d, λ=%f)', i, N, lambda));
end

fprintf('--------------------------------------------------\n');
fprintf('Visualización de %d topologías completada.\n', K);
fprintf('--------------------------------------------------\n');
fprintf('Resumen (promedio de las %d topologías):\n', K);
fprintf('  - Saltos promedio: %.6f\n', mean(all_avg_hops));
fprintf('  - Overlaps promedio: %.0f\n', mean(all_overlaps));
fprintf('--------------------------------------------------\n');