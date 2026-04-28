# tjunctionMixerMPI

这是一个面向本科教学的 OpenFOAM 并行实验案例，主题是：

`三维 T 型混合器中的稳态流动与被动标量输运`

## 运行前提

请先在 Linux 或 WSL 中加载 OpenFOAM 环境，例如：

```bash
source /opt/openfoam*/etc/bashrc
```

并确保 `gmsh`、`mpirun` 可用。

## 最快跑通方式

```bash
chmod +x Allrun Allclean scripts/*.sh
./Allrun
```

默认流程：

1. 生成 `medium` 级别的三维非结构网格
2. 编译 `partitionQuality`
3. 使用 `4` 核和 `scotch` 分区完成 `simpleFoam`
4. 在收敛速度场上运行 `scalarTransportFoam`

## 常用命令

生成网格：

```bash
./scripts/createMesh.sh medium
```

编译并行分析工具：

```bash
./scripts/compilePartitionQuality.sh
```

4 核流动求解：

```bash
./scripts/runFlowParallel.sh 4 scotch
```

4 核标量输运：

```bash
./scripts/runScalarParallel.sh 4 scotch
```

执行核数与分区方法对比：

```bash
PROCS="4 8 16" METHODS="simple hierarchical scotch" ./scripts/runScalingStudy.sh medium
```

## 结果位置

- 日志：`logs/`
- 分区统计：`reports/partitionQuality.*.csv`
- 汇总表：`reports/parallelSummary.csv`
- OpenFOAM 后处理：`postProcessing/`

## 教学建议

- 首次实验先固定 `medium + 4 核 + scotch`
- 跑通以后再比较 `simple`、`hierarchical`、`scotch`
- 最后再放大学生自由改变网格规模和核数，观察通信开销何时开始主导性能
