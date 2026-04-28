#include "fvCFD.H"
#include "processorPolyPatch.H"
#include "OFstream.H"
#include "OSspecific.H"

int main(int argc, char *argv[])
{
    argList::addNote
    (
        "Report cell-balance and processor-patch communication metrics "
        "for decomposed OpenFOAM cases."
    );

    #include "setRootCase.H"
    #include "createTime.H"
    #include "createMesh.H"

    const label myRank = Pstream::myProcNo();
    const label nProcs = Pstream::nProcs();

    const polyBoundaryMesh& patches = mesh.boundaryMesh();
    const surfaceScalarField& magSf = mesh.magSf();

    label localCells = mesh.nCells();
    label localInternalFaces = mesh.nInternalFaces();
    label localProcessorFaces = 0;
    scalar localProcessorArea = 0.0;

    forAll(patches, patchi)
    {
        if (isA<processorPolyPatch>(patches[patchi]))
        {
            localProcessorFaces += patches[patchi].size();
            localProcessorArea += sum(magSf.boundaryField()[patchi]);
        }
    }

    List<label> cellsByRank(nProcs, 0);
    List<label> internalFacesByRank(nProcs, 0);
    List<label> processorFacesByRank(nProcs, 0);
    List<scalar> processorAreaByRank(nProcs, 0.0);

    cellsByRank[myRank] = localCells;
    internalFacesByRank[myRank] = localInternalFaces;
    processorFacesByRank[myRank] = localProcessorFaces;
    processorAreaByRank[myRank] = localProcessorArea;

    Pstream::gatherList(cellsByRank);
    Pstream::gatherList(internalFacesByRank);
    Pstream::gatherList(processorFacesByRank);
    Pstream::gatherList(processorAreaByRank);

    if (Pstream::master())
    {
        label totalCells = 0;
        label totalInternalFaces = 0;
        label totalProcessorFacesOneSided = 0;
        scalar totalProcessorAreaOneSided = 0.0;

        label minCells = cellsByRank[0];
        label maxCells = cellsByRank[0];

        for (label rank = 0; rank < nProcs; ++rank)
        {
            totalCells += cellsByRank[rank];
            totalInternalFaces += internalFacesByRank[rank];
            totalProcessorFacesOneSided += processorFacesByRank[rank];
            totalProcessorAreaOneSided += processorAreaByRank[rank];

            minCells = min(minCells, cellsByRank[rank]);
            maxCells = max(maxCells, cellsByRank[rank]);
        }

        const scalar meanCells = totalCells > 0 ? scalar(totalCells)/scalar(nProcs) : 0.0;
        const scalar imbalanceRatio = meanCells > SMALL ? scalar(maxCells)/meanCells : 0.0;
        const label totalProcessorFacesUnique = totalProcessorFacesOneSided/2;
        const scalar totalProcessorAreaUnique = 0.5*totalProcessorAreaOneSided;
        const scalar processorFacesPerCell =
            totalCells > 0
          ? scalar(totalProcessorFacesUnique)/scalar(totalCells)
          : 0.0;

        Info<< nl
            << "Partition quality summary" << nl
            << "  nProcs                    : " << nProcs << nl
            << "  totalCells                : " << totalCells << nl
            << "  minCells                  : " << minCells << nl
            << "  maxCells                  : " << maxCells << nl
            << "  meanCells                 : " << meanCells << nl
            << "  imbalanceRatio            : " << imbalanceRatio << nl
            << "  totalInternalFaces        : " << totalInternalFaces << nl
            << "  totalProcessorFacesUnique : " << totalProcessorFacesUnique << nl
            << "  processorFacesPerCell     : " << processorFacesPerCell << nl
            << "  totalProcessorAreaUnique  : " << totalProcessorAreaUnique << nl
            << endl;

        const fileName postDir = runTime.globalPath()/"postProcessing";
        const fileName utilityDir = postDir/"partitionQuality";
        const fileName timeDir = utilityDir/runTime.timeName();

        mkDir(postDir);
        mkDir(utilityDir);
        mkDir(timeDir);

        OFstream summaryFile(timeDir/"summary.csv");
        summaryFile
            << "nProcs,totalCells,minCells,maxCells,meanCells,"
            << "imbalanceRatio,totalInternalFaces,totalProcessorFacesOneSided,"
            << "totalProcessorFacesUnique,processorFacesPerCell,"
            << "totalProcessorAreaOneSided,totalProcessorAreaUnique" << nl;

        summaryFile
            << nProcs << ','
            << totalCells << ','
            << minCells << ','
            << maxCells << ','
            << meanCells << ','
            << imbalanceRatio << ','
            << totalInternalFaces << ','
            << totalProcessorFacesOneSided << ','
            << totalProcessorFacesUnique << ','
            << processorFacesPerCell << ','
            << totalProcessorAreaOneSided << ','
            << totalProcessorAreaUnique << nl;

        OFstream rankFile(timeDir/"ranks.csv");
        rankFile << "rank,cells,internalFaces,processorFaces,processorArea" << nl;

        for (label rank = 0; rank < nProcs; ++rank)
        {
            rankFile
                << rank << ','
                << cellsByRank[rank] << ','
                << internalFacesByRank[rank] << ','
                << processorFacesByRank[rank] << ','
                << processorAreaByRank[rank] << nl;
        }
    }

    Info<< "partitionQuality finished." << endl;
    return 0;
}
