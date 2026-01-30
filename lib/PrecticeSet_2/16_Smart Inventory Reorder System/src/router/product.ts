import { Router } from "express";
import prisma from "../lib/prisma";

const router = Router();

/**
 * GET /
 * Welcome route
 */
router.get("/", (req, res) => {
  res.json({
    message: "Smart Inventory Reorder System API",
    endpoints: {
      "GET /products": "List all products",
      "GET /products/:id": "Get product by ID",
      "POST /products": "Create new product",
      "POST /products/:id/stock": "Record stock movement (IN/OUT)",
      "GET /reorder-analysis": "Get products that need reordering",
    },
  });
});

/**
 * GET /products
 * List all products
 */
router.get("/products", async (req, res) => {
  try {
    const products = await prisma.product.findMany({
      orderBy: { createdAt: "desc" },
    });

    res.json({
      count: products.length,
      products,
    });
  } catch (error) {
    res.status(500).json({
      error: "Internal server error",
    });
  }
});

/**
 * GET /products/:id
 * Get product by ID
 */
router.get("/products/:id", async (req, res) => {
  try {
    const { id } = req.params;

    const product = await prisma.product.findUnique({
      where: { id },
      include: {
        history: {
          orderBy: { createdAt: "desc" },
        },
      },
    });

    if (!product) {
      return res.status(404).json({
        error: "Product not found",
      });
    }

    res.json({ product });
  } catch (error) {
    res.status(500).json({
      error: "Internal server error",
    });
  }
});

/**
 * POST /products
 * Add new product
 */
router.post("/products", async (req, res) => {
  try {
    const {
      name,
      sku,
      currentStock,
      minStock,
      leadTimeDays,
    } = req.body;

    // basic validation
    if (!name || !sku) {
      return res.status(400).json({
        error: "name and sku are required",
      });
    }

    const product = await prisma.product.create({
      data: {
        name,
        sku,
        currentStock,
        minStock,
        leadTimeDays,
      },
    });

    res.status(201).json({
      message: "Product created successfully",
      product,
    });
  } catch (error: any) {
    if (error.code === "P2002") {
      return res.status(409).json({
        error: "SKU already exists",
      });
    }

    res.status(500).json({
      error: "Internal server error",
    });
  }
});

/**
 * POST /products/:id/stock
 * Record stock movement (IN/OUT)
 */
router.post("/products/:id/stock", async (req, res) => {
  try {
    const { id } = req.params;
    const { type, quantity } = req.body;

    // Validation
    if (!type || !quantity) {
      return res.status(400).json({
        error: "type and quantity are required",
      });
    }

    if (type !== "IN" && type !== "OUT") {
      return res.status(400).json({
        error: "type must be either IN or OUT",
      });
    }

    if (quantity <= 0) {
      return res.status(400).json({
        error: "quantity must be positive",
      });
    }

    // Check if product exists
    const product = await prisma.product.findUnique({
      where: { id },
    });

    if (!product) {
      return res.status(404).json({
        error: "Product not found",
      });
    }

    // Calculate new stock
    const stockChange = type === "IN" ? quantity : -quantity;
    const newStock = product.currentStock + stockChange;

    if (newStock < 0) {
      return res.status(400).json({
        error: "Insufficient stock for OUT operation",
      });
    }

    // Update product and create history in a transaction
    const [updatedProduct, history] = await prisma.$transaction([
      prisma.product.update({
        where: { id },
        data: { currentStock: newStock },
      }),
      prisma.productHistory.create({
        data: {
          productId: id,
          type,
          quantity,
        },
      }),
    ]);

    res.json({
      message: `Stock ${type} recorded successfully`,
      product: updatedProduct,
      history,
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: "Internal server error",
    });
  }
});

/**
 * GET /reorder-analysis
 * Analyze products and return those that need reordering
 * Formula: current_stock - (average_daily_usage × lead_time) <= minimum_stock
 */
router.get("/reorder-analysis", async (req, res) => {
  try {
    // Fetch all products with their history
    const products = await prisma.product.findMany({
      include: {
        history: {
          where: { type: "OUT" },
          orderBy: { createdAt: "desc" },
        },
      },
    });

    const reorderList = [];

    for (const product of products) {
      // Calculate average daily usage from history
      let averageDailyUsage = 0;

      if (product.history.length > 0) {
        // Get date range
        const oldestDate = new Date(
          product.history[product.history.length - 1].createdAt
        );
        const newestDate = new Date(product.history[0].createdAt);
        const daysDiff =
          Math.max(
            (newestDate.getTime() - oldestDate.getTime()) / (1000 * 60 * 60 * 24),
            1
          );

        // Calculate total usage
        const totalUsage = product.history.reduce(
          (sum, h) => sum + h.quantity,
          0
        );

        averageDailyUsage = totalUsage / daysDiff;
      }

      // Calculate forecasted demand during lead time
      const forecastedDemand = averageDailyUsage * product.leadTimeDays;

      // Calculate projected stock after lead time
      const projectedStock = product.currentStock - forecastedDemand;

      // Check if reorder is needed
      const needsReorder = projectedStock <= product.minStock;

      const analysis = {
        product: {
          id: product.id,
          name: product.name,
          sku: product.sku,
          currentStock: product.currentStock,
          minStock: product.minStock,
          leadTimeDays: product.leadTimeDays,
        },
        analysis: {
          averageDailyUsage: Math.round(averageDailyUsage * 100) / 100,
          forecastedDemand: Math.round(forecastedDemand * 100) / 100,
          projectedStock: Math.round(projectedStock * 100) / 100,
          needsReorder,
          daysUntilStockout: averageDailyUsage > 0 
            ? Math.round((product.currentStock / averageDailyUsage) * 100) / 100
            : null,
        },
      };

      if (needsReorder) {
        reorderList.push(analysis);
      }
    }

    res.json({
      timestamp: new Date().toISOString(),
      totalProducts: products.length,
      productsNeedingReorder: reorderList.length,
      reorderList,
      message:
        reorderList.length === 0
          ? "All products are sufficiently stocked"
          : `${reorderList.length} product(s) need reordering`,
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: "Internal server error",
    });
  }
});

export default router;
