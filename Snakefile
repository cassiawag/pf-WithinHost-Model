'''
Generating smoothed frequencies for ama1 dynamics.
'''
files=range(1,5001)
configfile: 'config/params.yaml'
rule all:
    input:
        paramsMechSame = 'output/paramsMech_same.npy',
        simsMechSame = 'output/simsMech_same.npz',
        paramsMechPerson = 'output/paramsMech_person.npy',
        simsMechPerson = 'output/simsMech_person.npz',
        paramsMechLocus = 'output/paramsMech_locus.npy',
        simsMechLocus = 'output/simsMech_locus.npz',
        paramsMechLocusPerson = 'output/paramsMech_personLocus.npy',
        simsMechLocusPerson = 'output/simsMech_personLocus.npz',
        paramsMechAll = 'output/paramsMech_all.npy',
        simsMechAll = 'output/simsMech_all.npz',
        paramsMechAllele = 'output/paramsMech_allele.npy',
        simsMechAllele = 'output/simsMech_allele.npz'

rule generate_mech:
    message: "Generating params to simulate under"
    params:
        lower =  lambda w: config[w.immType + "_lower"],
        upper = lambda w: config[w.immType + "_upper"],
        ints = config["ints_mech"],
        number = 5000
    output:
        dir = directory('output/params_{immType}/'),
        paramsDone = touch('output/{immType}_paramsDone.txt')
    conda:
        'config/antigens.yaml'
    shell:
        '''
        python code/generateParams.py \
            --lower {params.lower} \
            --upper {params.upper} \
            --ints {params.ints} \
            --number {params.number} \
            --outputdir {output.dir}
        '''

#rule simulate:
#    message: "Simulating range of params"
#    input:
#        params = 'output/params/params_{num}.npy'
#    output:
#        outcomes = 'output/outcomes/outcomes_{num}.npy'
#    conda:
#        'config/antigens.yaml'
#    shell:
#        '''
#        python code/simulateParams.py \
#           --input {input.params} \
#           --output {output.outcomes}
#        '''

rule simulate_mech:
    message: "Simulating range of params"
    input:
        paramsDone = 'output/{immType}_paramsDone.txt'
    params:
        immunityType = lambda w: w.immType,
        cutoff = 1,
        params = lambda w: 'output/params_' + w.immType + '/params_' + w.num + '.npy'
    output:
        outcomes = 'output/mech_outcomes_{immType}/mech_{num}.npy'
    conda:
        'config/antigens.yaml'
    shell:
        '''
        python code/simulateParamsMech.py \
            --input {params.params} \
            --immunity {params.immunityType} \
            --cutoff {params.cutoff} \
            --output {output.outcomes}
        '''

rule concat:
    message: "Combining results of the param sim"
    input:
        params = expand('output/params/params_{num}.npy',num=files),
        outcomes = expand('output/outcomes/outcomes_{num}.npy',num=files)
    output:
        params = 'output/params.npy',
        outcomes = 'output/sims.npz'
    shell:
        '''
        python code/concatSims.py \
            --in-params {input.params} \
            --in-sims {input.outcomes} \
            --out-params {output.params} \
            --out-sims {output.outcomes}
        '''

rule concat_mech:
    message: "Combining results of the param sim"
    input:
        #params = expand('output/mech_params/params_{num}.npy',num=files),
        outcomes = expand('output/mech_outcomes_{{immType}}/mech_{num}.npy',num=files)
    params:
        params = expand('output/params_{{immType}}/params_{num}.npy',num=files),
    output:
        params = 'output/paramsMech_{immType}.npy',
        outcomes = 'output/simsMech_{immType}.npz'
    shell:
        '''
        python code/concatSims.py \
            --in-params {params.params} \
            --in-sims {input.outcomes} \
            --out-params {output.params} \
            --out-sims {output.outcomes}
        '''
