#include "montecarlo.h"

/*
int main(int argc, char** argv){
    //inicialitzem MPI
    MPI_Init(&argc, &argv);

    //obtenim el numero de processos i el rang de cada procés
    int num_procs, rank;
    MPI_Comm_size(MPI_COMM_WORLD, &num_procs);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);

    printf("Hello world from rank %d / %d\n", rank, num_procs);
    //finalitzem MPI
    MPI_Finalize();
    return 0;
}*/

int main(int argc, char** argv){
    int d = 3;
    long NUM_SAMPLES = 1000000; 
    long SEED = time(NULL);

    //agafem els arguments del cli
    if(argc == 4){ //si hi ha 4 arguments
        d = atoi(argv[1]); //atoi perquè és int
        NUM_SAMPLES = atol(argv[2]); //atol perquè és long
        SEED = atol(argv[3]);
    }

    //inicialitzem MPI
    MPI_Init(&argc, &argv);
    int num_procs, rank;
    MPI_Comm_size(MPI_COMM_WORLD, &num_procs); //num processos
    MPI_Comm_rank(MPI_COMM_WORLD, &rank); //rank del procés

    pcg32_random_t rng;
    rng.state = SEED + rank;
    rng.inc = (rank << 16) | 0x3039;

    //distribuim les mostres entre els processos
    long samples_per_proc = NUM_SAMPLES / num_procs; //mostres per procés
    if(rank < NUM_SAMPLES % num_procs){ //si el procés és menor que el residu
        samples_per_proc++; //afegim una mostra
    }

    long count_inside = 0; //mostres dins la esfera local
    double start_time = MPI_Wtime(); //temps d'inici

    //realitzem el càlcul de Monte Carlo
    for(long i=0; i<samples_per_proc; i++){
        double sum = 0.0; //suma de les coordenades
        for(int j=0; j<d; j++){
            double ran = pcg32_random(&rng); //generem un número aleatori entre 0 i 1
            double x = 2.0*ran -1.0; //transformem a [-1, 1]
            sum += x*x; 
        }

        if(sum <= 1.0){ //si la suma és menor o igual a 1, està dins la esfera
            count_inside++; //incrementem el contador de mostres dins la esfera
        }
    }

    double elapsed_time = MPI_Wtime() - start_time; //temps transcorregut
    double max_elapsed;
    MPI_Reduce(&elapsed_time, &max_elapsed, 1, MPI_DOUBLE, MPI_MAX, 0, MPI_COMM_WORLD); //reducció del temps transcorregut

    long total_count_inside = 0; //contador total de mostres dins la esfera
    MPI_Reduce(&count_inside, &total_count_inside, 1, MPI_LONG, MPI_SUM, 0, MPI_COMM_WORLD); //reducció del contador de mostres dins la esfera

    if(rank == 0){ //si és el procés 0
        double phi_estimat = (double)total_count_inside / (double)NUM_SAMPLES;
        double phi_exacte = pow(M_PI, d) / tgamma(d/2.0 + 1.0)/ pow(2.0, d);
        double error = fabs(phi_estimat - phi_exacte);

        printf("Monte Carlo sphere/cube ratio estimation\n");
        printf("N: %ld samples, d: %d, seed %ld, size: %d\n", NUM_SAMPLES, d, SEED, num_procs);
        printf("Ratio = %.3e (%.3e) Err: %.2e\n", phi_estimat, phi_exacte, error);
        printf("Elapsed time: %.3f seconds\n", max_elapsed);
    }

    //finalitzem MPI
    MPI_Finalize();
    return 0;


}

