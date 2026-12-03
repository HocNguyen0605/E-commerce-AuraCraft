package dao;

import util.DBConnection;
import java.sql.*;
import java.util.*;

public class DisputeDAO {

    public boolean createDispute(int orderId, int buyerId, String reason, String description, String evidenceUrl) throws SQLException {
        String checkOrderSql = "SELECT id_shop, status FROM orders WHERE id = ? AND id_user = ?";
        String insertSql = "INSERT INTO order_disputes (id_order, id_buyer, id_shop, reason, description, evidence_url) VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement psCheck = conn.prepareStatement(checkOrderSql)) {
            psCheck.setInt(1, orderId);
            psCheck.setInt(2, buyerId);
            try (ResultSet rs = psCheck.executeQuery()) {
                if (!rs.next()) return false;
                String status = rs.getString("status");
                if (!"shipping".equals(status) && !"completed".equals(status)) {
                    return false;
                }
                int shopId = rs.getInt("id_shop");

                try (PreparedStatement psIns = conn.prepareStatement(insertSql)) {
                    psIns.setInt(1, orderId);
                    psIns.setInt(2, buyerId);
                    psIns.setInt(3, shopId);
                    psIns.setString(4, reason);
                    psIns.setString(5, description);
                    psIns.setString(6, evidenceUrl);
                    return psIns.executeUpdate() > 0;
                }
            }
        }
    }

    public boolean replyDispute(int disputeId, int shopId, String sellerReply) throws SQLException {
        String sql = "UPDATE order_disputes SET seller_reply = ?, status = 'seller_replied' " +
                "WHERE id = ? AND id_shop = ? AND status = 'open'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, sellerReply);
            ps.setInt(2, disputeId);
            ps.setInt(3, shopId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean resolveDispute(int disputeId, boolean approveRefund, String adminNote) throws SQLException {
        String newDisputeStatus = approveRefund ? "resolved_refund" : "resolved_rejected";
        String updateDisputeSql = "UPDATE order_disputes SET status = ?, admin_note = ? WHERE id = ?";
        String getOrderSql = "SELECT id_order FROM order_disputes WHERE id = ?";
        String updateOrderSql = "UPDATE orders SET status = 'refunded' WHERE id = ?";

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            try (PreparedStatement psUpd = conn.prepareStatement(updateDisputeSql)) {
                psUpd.setString(1, newDisputeStatus);
                psUpd.setString(2, adminNote);
                psUpd.setInt(3, disputeId);
                if (psUpd.executeUpdate() == 0) {
                    conn.rollback();
                    return false;
                }
            }

            if (approveRefund) {
                int orderId = -1;
                try (PreparedStatement psGet = conn.prepareStatement(getOrderSql)) {
                    psGet.setInt(1, disputeId);
                    try (ResultSet rs = psGet.executeQuery()) {
                        if (rs.next()) orderId = rs.getInt("id_order");
                    }
                }
                if (orderId > 0) {
                    try (PreparedStatement psOrd = conn.prepareStatement(updateOrderSql)) {
                        psOrd.setInt(1, orderId);
                        psOrd.executeUpdate();
                    }
                }
            }

            conn.commit();
            return true;
        } catch (SQLException e) {
            if (conn != null) conn.rollback();
            throw e;
        } finally {
            if (conn != null) {
                conn.setAutoCommit(true);
                conn.close();
            }
        }
    }

    public List<Map<String, Object>> getDisputes(Integer shopId) {
        List<Map<String, Object>> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT d.*, u.name AS buyer_name, s.name AS shop_name, o.amount AS order_amount " +
                        "FROM order_disputes d " +
                        "JOIN users u ON d.id_buyer = u.id " +
                        "JOIN shops s ON d.id_shop = s.id " +
                        "JOIN orders o ON d.id_order = o.id "
        );
        if (shopId != null) {
            sql.append("WHERE d.id_shop = ? ");
        }
        sql.append("ORDER BY d.created_at DESC");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            if (shopId != null) ps.setInt(1, shopId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    row.put("id", rs.getInt("id"));
                    row.put("orderId", rs.getInt("id_order"));
                    row.put("buyerName", rs.getString("buyer_name"));
                    row.put("shopName", rs.getString("shop_name"));
                    row.put("orderAmount", rs.getBigDecimal("order_amount"));
                    row.put("reason", rs.getString("reason"));
                    row.put("description", rs.getString("description"));
                    row.put("evidenceUrl", rs.getString("evidence_url"));
                    row.put("sellerReply", rs.getString("seller_reply"));
                    row.put("adminNote", rs.getString("admin_note"));
                    row.put("status", rs.getString("status"));
                    row.put("createdAt", rs.getTimestamp("created_at"));
                    list.add(row);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Set<Integer> getDisputedOrderIdsByBuyer(int buyerId) {
        Set<Integer> ids = new HashSet<>();
        String sql = "SELECT id_order FROM order_disputes WHERE id_buyer = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, buyerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) ids.add(rs.getInt("id_order"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return ids;
    }
}
