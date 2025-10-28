% -----------------------------------------------------------------
% SCRIPT: plot_results.m
% -----------------------------------------------------------------
% PASO 3: EVALUACIÓN Y GRÁFICOS
%
% Este script carga los resultados finales de la simulación 
% ('dataset_metricas_spectral_degree.mat') y genera gráficos
% y estadísticas agregadas sobre las métricas de rendimiento.
% -----------------------------------------------------------------

clear; 
clc; 
close all;

%% Paso 1: Cargar el Dataset de Métricas
nombre_archivo = 'dataset_metricas_spectral_degree.mat';

if ~exist(nombre_archivo, 'file')
    fprintf('Error: No se encuentra el archivo "%s".\n', nombre_archivo);
    fprintf('Asegúrate de haber ejecutado "routingoverlaps.m" (Final) primero.\n');
    return; 
end

% Cargamos las variables clave: 'all_avg_hops', 'all_overlaps', 'K', 'N', 'lambda'
load(nombre_archivo);

fprintf('Datos de métricas cargados. Generando análisis para K=%d topologías...\n', K);

%% Paso 2: Imprimir Resumen Estadístico en Consola
% Mostramos un resumen detallado de los resultados de las K simulaciones.

fprintf('--------------------------------------------------\n');
fprintf('Análisis Estadístico Agregado (K=%d Topologías)\n', K);
fprintf('Parámetros: N=%d, λ=%.2f, k=%d\n', N, lambda, k);
fprintf('--------------------------------------------------\n');

fprintf('Métrica: Saltos Promedio (por topología)\n');
fprintf('  - Media:   %.4f\n', mean(all_avg_hops));
fprintf('  - Mediana: %.4f\n', median(all_avg_hops));
fprintf('  - Desv. Estándar: %.4f\n', std(all_avg_hops));
fprintf('  - Mín:     %.4f\n', min(all_avg_hops));
fprintf('  - Máx:     %.4f\n', max(all_avg_hops));
fprintf('\n');

fprintf('Métrica: Overlaps (por topología)\n');
fprintf('  - Media:   %.2f\n', mean(all_overlaps));
fprintf('  - Mediana: %.2f\n', median(all_overlaps));
fprintf('  - Desv. Estándar: %.2f\n', std(all_overlaps));
fprintf('  - Mín:     %.0f\n', min(all_overlaps));
fprintf('  - Máx:     %.0f\n', max(all_overlaps));
fprintf('--------------------------------------------------\n');

%% Paso 3: Generar Gráficos de Evaluación

% ----- Gráfico 1: Histograma de Saltos Promedio -----
% Muestra cómo se distribuyen los valores de saltos promedio
% a través de las 100 topologías.

figure;
histogram(all_avg_hops, 20); % Usamos 20 "bins" o barras
title(sprintf('Distribución de Saltos Promedio (K=%d)', K));
xlabel('Saltos Promedio por Topología');
ylabel('Frecuencia (Nro. de Topologías)');
grid on;

% ----- Gráfico 2: Histograma de Overlaps -----
% Muestra la distribución del conteo de overlaps.

figure;
histogram(all_overlaps, 20);
title(sprintf('Distribución de Overlaps (K=%d)', K));
xlabel('Conteo de Overlaps (Cálculo Original)');
ylabel('Frecuencia (Nro. de Topologías)');
grid on;

% ----- Gráfico 3: Correlación Saltos vs. Overlaps -----
% Muestra si existe una relación entre las dos métricas.
% (Ej: ¿Las topologías con más saltos también tienen más overlaps?)

figure;
scatter(all_avg_hops, all_overlaps, 'filled', 'MarkerFaceAlpha', 0.6);
title(sprintf('Correlación: Saltos vs. Overlaps (K=%d)', K));
xlabel('Saltos Promedio');
ylabel('Conteo de Overlaps');
grid on;

% Opcional: Añadir una línea de tendencia (regresión lineal)
hold on;
p = polyfit(all_avg_hops, all_overlaps, 1); % Ajuste lineal
x_fit = linspace(min(all_avg_hops), max(all_avg_hops), 100);
y_fit = polyval(p, x_fit);
plot(x_fit, y_fit, 'r-', 'LineWidth', 2);
legend('Datos (Topologías)', 'Línea de Tendencia', 'Location', 'best');
hold off;

fprintf('Se han generado 3 gráficos de evaluación.\n');