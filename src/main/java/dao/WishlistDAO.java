package dao;

import util.DBConnection;

import java.sql.*;
import java.util.*;

public class WishlistDAO {

    public boolean toggleWishlist(int userId, int productId) throws SQLException {
        String checkSql = "SELECT id FROM wishlists WHERE id_user = ? AND id_product = ?";
        String deleteSql = "DELETE FROM wishlists WHERE id_user = ? AND id_product = ?";
        String insertSql = "INSERT INTO wishlists (id_user, id_product) VALUES (?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement psCheck = conn.prepareStatement(checkSql)) {
            psCheck.setInt(1, userId);
            psCheck.setInt(2, productId);
            try (ResultSet rs = psCheck.executeQuery()) {
                if (rs.next()) {
                    try (PreparedStatement psDel = conn.prepareStatement(deleteSql)) {
                        psDel.setInt(1, userId);
                        psDel.setInt(2, productId);
                        psDel.executeUpdate();
                    }
                    return false;
                } else {
                    try (PreparedStatement psIns = conn.prepareStatement(insertSql)) {
                        psIns.setInt(1, userId);
                        psIns.setInt(2, productId);
                        psIns.executeUpdate();
                    }
                    return true;
                }
            }
        }
    }

    public Set<Integer> getLikedProductIds(int userId) {
        Set<Integer> ids = new HashSet<>();
        String sql = "SELECT id_product FROM wishlists WHERE id_user = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ids.add(rs.getInt("id_product"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return ids;
    }

    public List<Map<String, Object>> getWishlistProducts(int userId) {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT p.id, p.name, p.price, p.stock, p.sold_count, " +
                "COALESCE(p.base_image, (SELECT pi.url FROM productimages pi WHERE pi.id_product = p.id LIMIT 1)) AS image_url " +
                "FROM wishlists w " +
                "JOIN products p ON w.id_product = p.id " +
                "WHERE w.id_user = ? AND p.status = 'active' " +
                "ORDER BY w.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> item = new HashMap<>();
                    item.put("id", rs.getInt("id"));
                    item.put("name", rs.getString("name"));
                    item.put("price", rs.getBigDecimal("price"));
                    item.put("stock", rs.getInt("stock"));
                    item.put("soldCount", rs.getInt("sold_count"));
                    item.put("imageUrl", rs.getString("image_url"));
                    list.add(item);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
}
