function write_of_scalar(casedir, name, x, y, z, S)
    fp = fullfile(casedir, '0', name);
    fid = fopen(fp, 'w');
    fprintf(fid, 'FoamFile\n{\n');
    fprintf(fid, '    version     2.0;\n');
    fprintf(fid, '    format      ascii;\n');
    fprintf(fid, '    class       volScalarField;\n');
    fprintf(fid, '    object      %s;\n', name);
    fprintf(fid, '}\n\n');
    fprintf(fid, 'dimensions      [1 -1 -2 0 0 0 0];\n\n');
    nx = length(x); ny = length(y); nz = length(z);
    N = nx * ny * nz;
    fprintf(fid, 'internalField   nonuniform List<scalar>\n');
    fprintf(fid, '%d\n(\n', N);
    for k = 1:nz
        for j = 1:ny
            for i = 1:nx
                fprintf(fid, '%e\n', S(i,j,k));
            end
        end
    end
    fprintf(fid, ')\n;\n\n');
    fprintf(fid, 'boundaryField\n{\n');
    fprintf(fid, '    ".*"\n    {\n');
    fprintf(fid, '        type            calculated;\n');
    fprintf(fid, '        value           uniform 0;\n');
    fprintf(fid, '    }\n}\n');
    fclose(fid);
end
