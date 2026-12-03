<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="vi_VN"/>
<%
    if (request.getAttribute("productDetailReady") == null) {
        String target = request.getContextPath() + "/pages/product-detail";
        if (request.getQueryString() != null && !request.getQueryString().isBlank()) target += "?" + request.getQueryString();
        response.sendRedirect(response.encodeRedirectURL(target));
        return;
    }
%>
<!DOCTYPE html>
<html lang="vi">


<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>
        <c:out value="${product.name}"/> — AuraCraft
    </title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/header-footer.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/pages/styleProduct-detail.css">
    <style>
        .pd-gallery-main {
            background: #f7f3f0 center/contain no-repeat
        }

        .pd-gallery-main img {
            width: 100%;
            height: 100%;
            /*object-fit: contain*/
        }

        .pd-thumb {
            background: #f7f3f0 center/cover no-repeat;
            cursor: pointer
        }

        .pd-stock {
            margin: 12px 0;
            color: #66514c
        }

        .pd-stock.out {
            color: #ad3434
        }

        .pd-actions button:disabled {
            opacity: .55;
            cursor: not-allowed
        }

        .pd-empty {
            padding: 24px;
            background: #fff;
            border-radius: 12px;
            color: #735e5a
        }

    </style>
</head>

<body>
<div id="header-placeholder"></div>
<main class="container pd-wrap" data-context="${pageContext.request.contextPath}" data-id="${product.id}" data-category="<c:out value='${product.categoryName}'/>" data-shop="<c:out value='${product.shopName}'/>" data-database-cart="${databaseCartAvailable}">
    <nav class="breadcrumb" aria-label="Điều hướng">
        <a href="${pageContext.request.contextPath}/pages/products">Sản phẩm</a> /
        <a href="${pageContext.request.contextPath}/pages/products?category=${product.categoryId}&amp;categoryFilter=1"><c:out
                value="${product.categoryName}"/></a> /
        <strong aria-current="page"><c:out value="${product.name}"/></strong>
    </nav>
    <section class="pd-top">
        <div class="pd-gallery">
            <div class="pd-gallery-main" id="pdGalleryMain">
                <c:choose>
                    <c:when test="${not empty productImages}">
                        <img id="pdMainImage" src="${productImages[0]}" alt="${product.name}">
                    </c:when>
                    <c:otherwise><span>Chưa có ảnh sản phẩm</span></c:otherwise>
                </c:choose>
            </div>
            <div class="pd-gallery-thumbs" id="pdThumbs">
                <c:forEach items="${productImages}" var="image" varStatus="loop">
                    <button type="button"
                            class="pd-thumb${loop.first ? ' is-active' : ''}"
                            data-image="${image}" aria-label="Xem ảnh ${loop.count}" aria-pressed="${loop.first}">
                        <img src="${image}" alt="${product.name} — ảnh ${loop.count}" loading="lazy">
                    </button>
                </c:forEach>
            </div>
        </div>
        <div class="pd-info">


            <h1>
                <c:out value="${product.name}"/>
            </h1>
            <button type="button" class="btn-wishlist ${likedIds != null && likedIds.contains(product.id) ? 'liked' : ''}"
                    onclick="toggleWishlist(${product.id}, this)">♥</button>
            <div class="pd-rating"><span class="stars">★★★★★</span> <span>
                        <fmt:formatNumber value="${product.rating}" maxFractionDigits="1"/>
                        (${product.reviewCount} đánh giá) · Đã bán ${product.soldCount}
                    </span></div>
            <div class="pd-price">
                <fmt:formatNumber value="${product.price}" type="number" groupingUsed="true"/>đ
            </div>
            <p class="pd-introduction">
                <c:out value="${productIntroduction}"/>
            </p>
            <p class="pd-stock${product.stock lt 1 ? ' out' : ''}">
                <c:choose>
                    <c:when test="${product.stock gt 0}">Còn ${product.stock} sản phẩm</c:when>
                    <c:otherwise>Sản phẩm tạm hết hàng</c:otherwise>
                </c:choose>
            </p>
            <div class="pd-qty-row"><label for="qty">Số lượng</label>
                <div class="stepper">
                    <button type="button" id="qtyMinus" aria-label="Giảm">−</button>
                    <input
                            type="number" id="qty" value="1" min="1" max="${product.stock}" ${product.stock lt 1
                            ? 'disabled' : '' }>
                    <button type="button" id="qtyPlus" aria-label="Tăng" ${product.stock lt
                            1 ? 'disabled' : '' }>+
                    </button>
                </div>
            </div>
            <div class="pd-actions">
                <button class="btn btn-outline" id="pdAddToCartBtn" ${product.stock lt 1
                        ? 'disabled' : '' }>Thêm vào giỏ
                </button>
                <button class="btn btn-primary" id="pdBuyNowBtn"
                ${product.stock lt 1 ? 'disabled' : '' }>Mua ngay
                </button>
            </div>
            <p id="pdActionMessage" role="status" aria-live="polite"></p>
            <c:choose>
                <c:when test="${not empty product.baseType and product.baseType eq 'bracelet'}"><c:set var="customizerType" value="bracelet"/></c:when>
                <c:when test="${product.categoryId eq 2}"><c:set var="customizerType" value="necklace"/></c:when>
                <c:when test="${fn:contains(product.name, 'Vòng') or fn:contains(product.name, 'Vong')}"><c:set var="customizerType" value="bracelet"/></c:when>
                <c:when test="${product.categoryId eq 3}"><c:set var="customizerType" value="charm"/></c:when>
                <c:otherwise><c:set var="customizerType" value="bracelet"/></c:otherwise>
            </c:choose>
            <c:url var="customizerUrl" value="/pages/customizer">
                <c:param name="type" value="${customizerType}"/>
                <c:param name="id" value="${product.id}"/>
                <c:param name="name" value="${product.name}"/>
                <c:param name="shop" value="${product.shopName}"/>
                <c:param name="shopId" value="${product.shopId}"/>
                <c:param name="context" value="${pageContext.request.contextPath}"/>
            </c:url>
            <c:if test="${product.shopHasDesignCharms}">
                <a href="${customizerUrl}"
                   class="custom-cta"><span class="custom-cta-icon">✎</span><span><strong>Thiết kế tùy chỉnh</strong><small>Giữ nguyên mẫu sản phẩm, thay đổi charm theo ý bạn</small></span></a>
            </c:if>
        </div>
    </section>
    <section class="pd-shop-section">
        <c:url var="shopProfileUrl" value="/pages/shop-profile">
            <c:param name="id" value="${product.shopId}"/>
        </c:url>
        <h3>Cửa hàng</h3><a href="${shopProfileUrl}"
                            class="pd-shop"><span class="pd-shop-avatar">
                    <c:out value="${product.shopName.substring(0,1)}"/>
                </span><span class="pd-shop-body"><strong class="pd-shop-name">
                        <c:out value="${product.shopName}"/>
                    </strong><span class="pd-shop-meta">★
                        <fmt:formatNumber value="${product.shopRating}" minFractionDigits="1" maxFractionDigits="1"/> · Người bán trên AuraCraft
                    </span></span><span class="pd-shop-arrow">›</span></a>
    </section>
    <section class="pd-desc card">
        <h3>Mô tả sản phẩm</h3>
        <p>
            <c:out value="${product.description}"/>
        </p>
    </section>
    <section class="pd-desc card">
        <h3>Thông tin sản phẩm &amp; hướng dẫn bảo quản</h3>
        <p><strong>Danh mục:</strong> <c:out value="${product.categoryName}"/> · <strong>Gian hàng:</strong> <c:out value="${product.shopName}"/> · <strong>Tình trạng:</strong> <c:choose><c:when test="${product.stock gt 0}">Còn hàng</c:when><c:otherwise>Hết hàng</c:otherwise></c:choose></p>
        <p>Bảo quản nơi khô ráo, tránh tiếp xúc lâu với nước hoa, hóa chất và độ ẩm cao. Lau nhẹ bằng khăn mềm sau khi sử dụng.</p>
    </section>
    <section class="pd-reviews" id="reviews">
        <h2 class="section-title">Đánh giá từ người mua</h2>
        <p class="pd-review-summary">${product.reviewCount} đánh giá · Trung bình
            <fmt:formatNumber value="${product.rating}" maxFractionDigits="1"/>/5
        </p>
        <c:choose>
            <c:when test="${not empty reviews}">
                <div class="pd-review-carousel">
                    <button class="review-nav prev" type="button" aria-label="Xem đánh giá trước">‹</button>
                    <div class="review-grid" id="reviewGrid">
                        <c:forEach items="${reviews}" var="review">
                            <article class="review-card card">
                                <div class="review-head"><strong>
                                    <c:out value="${review.reviewerName}"/>
                                </strong><span class="review-stars">
                                        <c:forEach begin="1" end="5" var="star">
                                            <c:choose>
                                                <c:when test="${star le review.rating}">★</c:when>
                                                <c:otherwise>☆</c:otherwise>
                                            </c:choose>
                                        </c:forEach>
                                    </span></div>
                                <c:if test="${not empty review.comment}"><p><c:out value="${review.comment}"/></p></c:if>
                                <c:if test="${not empty review.images}">
                                    <div class="pd-review-images">
                                        <c:forEach items="${review.images}" var="reviewImage">
                                            <img src="${pageContext.request.contextPath}/${reviewImage}" alt="Ảnh do người mua đăng tải" loading="lazy">
                                        </c:forEach>
                                    </div>
                                </c:if>
                                <small>
                                <fmt:formatDate value="${review.date}" pattern="dd/MM/yyyy"/>
                            </small>
                            </article>
                        </c:forEach>
                    </div>
                    <button class="review-nav next" type="button" aria-label="Xem đánh giá tiếp theo">›</button>
                </div>
            </c:when>
            <c:otherwise>
                <p class="pd-empty">Sản phẩm chưa có đánh giá.</p>
            </c:otherwise>
        </c:choose>
        <c:if test="${reviewStatus eq 'success'}"><div class="pd-review-success" id="reviewSuccessToast" role="status"><i class="fa-solid fa-circle-check" aria-hidden="true"></i><span>Cảm ơn bạn! Đánh giá của bạn đã được gửi.</span><button type="button" aria-label="Đóng thông báo" onclick="this.parentElement.classList.add('is-hiding')">&times;</button></div></c:if>
        <c:if test="${reviewStatus eq 'invalid-image' or reviewStatus eq 'too-many-images'}"><div class="pd-review-error" role="alert">Vui lòng chọn tối đa 4 ảnh JPG, PNG hoặc WEBP hợp lệ (không quá 2 MB mỗi ảnh).</div></c:if>
        <c:if test="${reviewStatus eq 'not-eligible'}"><div class="pd-review-error" role="alert">Đơn hàng này chưa đủ điều kiện đánh giá hoặc bạn đã đánh giá sản phẩm trong đơn hàng đó.</div></c:if>
        <c:if test="${not empty reviewableOrders}">
            <form class="pd-review-form card" action="${pageContext.request.contextPath}/pages/product-review" method="post" enctype="multipart/form-data">
                <div class="pd-review-form-heading">
                    <span class="pd-review-form-icon"><i class="fa-solid fa-pen-to-square" aria-hidden="true"></i></span>
                    <div><h3>Chia sẻ cảm nhận của bạn</h3><p>Đánh giá thật của bạn giúp khách hàng khác chọn sản phẩm phù hợp.</p></div>
                </div>
                <input type="hidden" name="productId" value="${product.id}">
                <label class="pd-review-label" for="reviewOrder">Đơn hàng</label>
                <select id="reviewOrder" name="orderId" required><c:forEach items="${reviewableOrders}" var="orderId"><option value="${orderId}" ${preferredReviewOrder eq orderId ? 'selected' : ''}>Đơn hàng #${orderId}</option></c:forEach></select>
                <fieldset class="pd-review-rating">
                    <legend class="pd-review-label">Bạn chấm sản phẩm này thế nào?</legend>
                    <div class="pd-review-stars" role="radiogroup" aria-label="Chọn số sao">
                        <input id="reviewRating5" type="radio" name="rating" value="5" required checked><label for="reviewRating5" aria-label="5 sao">★</label>
                        <input id="reviewRating4" type="radio" name="rating" value="4"><label for="reviewRating4" aria-label="4 sao">★</label>
                        <input id="reviewRating3" type="radio" name="rating" value="3"><label for="reviewRating3" aria-label="3 sao">★</label>
                        <input id="reviewRating2" type="radio" name="rating" value="2"><label for="reviewRating2" aria-label="2 sao">★</label>
                        <input id="reviewRating1" type="radio" name="rating" value="1"><label for="reviewRating1" aria-label="1 sao">★</label>
                    </div>
                    <span class="pd-review-rating-hint">Chạm vào số sao để lựa chọn</span>
                </fieldset>
                <label class="pd-review-label" for="reviewComment">Nhận xét</label>
                <textarea id="reviewComment" name="comment" maxlength="2000" rows="4" placeholder="Sản phẩm có đúng như mong đợi? Chia sẻ trải nghiệm của bạn nhé."></textarea>
                <label class="pd-review-label" for="reviewImages">Ảnh sản phẩm <span>(không bắt buộc)</span></label>
                <input class="pd-review-file" id="reviewImages" type="file" name="reviewImages" accept="image/jpeg,image/png,image/webp" multiple>
                <small class="pd-review-upload-hint">Tối đa 4 ảnh · JPG, PNG hoặc WEBP · 2 MB mỗi ảnh</small>
                <div class="pd-review-image-preview" id="reviewImagePreview" aria-live="polite"></div>
                <div class="pd-review-form-footer"><small>Nhận xét tối đa 2.000 ký tự</small><button class="btn btn-primary" type="submit"><i class="fa-solid fa-paper-plane" aria-hidden="true"></i> Gửi đánh giá</button></div>
            </form>
        </c:if>
    </section>
    <%-- Gợi ý từ luật kết hợp (Association Rules): chỉ hiện khi sản phẩm này có luật --%>
    <c:if test="${not empty recommendedProducts}">
    <section class="pd-shop-suggestions" id="pdRecommendations">
        <h2 class="section-title">Có thể bạn cũng thích</h2>
        <div class="similar-carousel">
        <button class="review-nav prev" type="button" aria-label="Xem gợi ý trước" data-carousel="recommendGrid">‹</button>
        <div class="shop-suggest-grid" id="recommendGrid">
            <c:forEach items="${recommendedProducts}" var="rec"><article class="similar-product-card"><a class="shop-suggest-item"
                    href="${pageContext.request.contextPath}/pages/product-detail?id=${rec.id}">
                <c:choose>
                    <c:when test="${not empty rec.image}">
                        <div class="shop-suggest-img" style="background-image:url('${rec.image}')"></div>
                    </c:when>
                    <c:otherwise>
                        <div class="shop-suggest-img">AuraCraft</div>
                    </c:otherwise>
                </c:choose>
                <div class="shop-suggest-body"><strong><c:out value="${rec.name}"/></strong><span class="shop-suggest-price">
                    <fmt:formatNumber value="${rec.price}" type="number" groupingUsed="true"/>đ
                </span><span class="shop-suggest-rating">★
                    <fmt:formatNumber value="${rec.rating}" maxFractionDigits="1"/>
                    · Đã bán ${rec.soldCount}
                </span></div>
            </a><button type="button" class="btn btn-outline similar-add-cart" data-id="${rec.id}" data-name="<c:out value='${rec.name}'/>" data-price="${rec.price}" data-stock="${rec.stock}" data-category="<c:out value='${rec.categoryName}'/>" data-shop="<c:out value='${rec.shopName}'/>">Thêm giỏ hàng</button></article></c:forEach>
        </div>
        <button class="review-nav next" type="button" aria-label="Xem gợi ý tiếp theo" data-carousel="recommendGrid">›</button>
        </div>
    </section>
    </c:if>
    <section class="pd-shop-suggestions" id="pdShopSuggestions">
        <h2 class="section-title">Sản phẩm cùng danh mục</h2>
        <div class="similar-carousel">
            <button class="review-nav prev" type="button" aria-label="Xem sản phẩm trước" data-carousel="similarGrid">‹</button>
            <div class="shop-suggest-grid" id="similarGrid">
                <c:choose>
                    <c:when test="${not empty similarProducts}">
                        <c:forEach items="${similarProducts}" var="similar"><article class="similar-product-card"><a class="shop-suggest-item"
                                                                                                                     href="${pageContext.request.contextPath}/pages/product-detail?id=${similar.id}">
                            <c:choose>
                                <c:when test="${not empty similar.image}">
                                    <div class="shop-suggest-img"
                                         style="background-image:url('${similar.image}')">
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div class="shop-suggest-img">AuraCraft</div>
                                </c:otherwise>
                            </c:choose>
                            <div class="shop-suggest-body"><strong>
                                <c:out value="${similar.name}"/>
                            </strong><span class="shop-suggest-price">
                                        <fmt:formatNumber value="${similar.price}" type="number" groupingUsed="true"/>đ
                                    </span><span class="shop-suggest-rating">★
                                        <fmt:formatNumber value="${similar.rating}" maxFractionDigits="1"/>
                                        · Đã bán ${similar.soldCount}
                                    </span></div>
                        </a><button type="button" class="btn btn-outline similar-add-cart" data-id="${similar.id}" data-name="<c:out value='${similar.name}'/>" data-price="${similar.price}" data-stock="${similar.stock}" data-category="<c:out value='${similar.categoryName}'/>" data-shop="<c:out value='${similar.shopName}'/>">Thêm giỏ hàng</button></article></c:forEach>
                    </c:when>
                    <c:otherwise>
                        <p class="pd-empty">Chưa có sản phẩm tương tự.</p>
                    </c:otherwise>
                </c:choose>
            </div>
            <button class="review-nav next" type="button" aria-label="Xem sản phẩm tiếp theo" data-carousel="similarGrid">›</button>
        </div>
    </section>
</main>
<div id="footer-placeholder"></div>
<script>
    const root = document.querySelector('.pd-wrap'), ctx = root.dataset.context, productId = root.dataset.id,
        stock = Number(document.getElementById('qty')?.max || 0), qty = document.getElementById('qty');
    const reviewGrid = document.getElementById('reviewGrid');
    if (reviewGrid) {
        const prev = document.querySelector('.review-nav.prev'), next = document.querySelector('.review-nav.next');
        const updateArrows = () => {
            prev.disabled = reviewGrid.scrollLeft <= 2;
            next.disabled = reviewGrid.scrollLeft + reviewGrid.clientWidth >= reviewGrid.scrollWidth - 2;
        };
        prev.addEventListener('click', () => reviewGrid.scrollBy({left: -Math.max(300, reviewGrid.clientWidth * .8), behavior: 'smooth'}));
        next.addEventListener('click', () => reviewGrid.scrollBy({left: Math.max(300, reviewGrid.clientWidth * .8), behavior: 'smooth'}));
        reviewGrid.addEventListener('scroll', updateArrows, {passive: true});
        window.addEventListener('resize', updateArrows);
        requestAnimationFrame(updateArrows);
    }
    ['similarGrid', 'recommendGrid'].forEach(gridId => {
        const grid = document.getElementById(gridId);
        if (!grid) return;
        const prev = document.querySelector('[data-carousel="' + gridId + '"].prev');
        const next = document.querySelector('[data-carousel="' + gridId + '"].next');
        const updateArrows = () => {
            prev.disabled = grid.scrollLeft <= 2;
            next.disabled = grid.scrollLeft + grid.clientWidth >= grid.scrollWidth - 2;
        };
        prev.addEventListener('click', () => grid.scrollBy({left: -Math.max(300, grid.clientWidth * .8), behavior: 'smooth'}));
        next.addEventListener('click', () => grid.scrollBy({left: Math.max(300, grid.clientWidth * .8), behavior: 'smooth'}));
        grid.addEventListener('scroll', updateArrows, {passive: true});
        window.addEventListener('resize', updateArrows);
        requestAnimationFrame(updateArrows);
    });
    document.querySelectorAll('.pd-thumb').forEach(b => b.addEventListener('click', () => {
        document.querySelectorAll('.pd-thumb').forEach(x => { x.classList.remove('is-active'); x.setAttribute('aria-pressed', 'false'); });
        b.classList.add('is-active');
        b.setAttribute('aria-pressed', 'true');
        const img = document.getElementById('pdMainImage');
        if (img) { img.src = b.dataset.image; img.alt = b.querySelector('img')?.alt || img.alt; }
    }));
    document.getElementById('qtyMinus')?.addEventListener('click', () => qty.value = Math.max(1, (+qty.value || 1) - 1));
    document.getElementById('qtyPlus')?.addEventListener('click', () => qty.value = Math.min(stock, (+qty.value || 1) + 1));

    async function addCart(goCheckout) {
        const amount = Math.max(1, Math.min(stock, parseInt(qty.value, 10) || 1));
        qty.value = amount;
        const name = document.querySelector('.pd-info h1').textContent.trim();
        const cartItem = {id:Number(productId),name,price:Number('${product.price}'),image:document.getElementById('pdMainImage')?.src||'',categoryName:root.dataset.category,shopName:root.dataset.shop,stock,selected:true,quantity:amount};
        let amountAdded = amount;
        if (root.dataset.databaseCart === 'true') {
            try {
                const response = await fetch(ctx + '/api/cart', {method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded;charset=UTF-8'},body:new URLSearchParams({action:'add',productId,quantity:String(amount)})});
                const result = await response.json();
                if (!response.ok) throw new Error(result.message || 'Không thể thêm vào giỏ hàng.');
                amountAdded = result.quantityAdded;
            } catch (error) { window.alert(error.message); return; }
        } else {
            const cart = JSON.parse(localStorage.getItem('AuraCraftCart') || '[]');
            const item = cart.find(x => String(x.id) === productId);
            if (item) { item.quantity = Math.min(stock, item.quantity + amount); item.selected = true; } else cart.push({
                ...cartItem
            });
            localStorage.setItem('AuraCraftCart', JSON.stringify(cart));
        }
        window.dispatchEvent(new Event('auracraft:cart-updated'));
        if (goCheckout) {
            cartItem.quantity = amount;
            localStorage.setItem('AuraCraftCheckoutCart', JSON.stringify([cartItem]));
            localStorage.setItem('AuraCraftCheckoutSource', root.dataset.databaseCart === 'true' ? 'database' : 'browser');
            location.href = ctx + '/pages/checkout?fromCart=1&productIds=' + encodeURIComponent(productId);
        } else {
            const shortName = name.length > 32 ? name.slice(0, 32).trimEnd() + '…' : name;
            window.alert('Đã thêm thành công ' + amountAdded + ' x ' + shortName + ' vào giỏ hàng.');
        }
    }

    document.getElementById('pdAddToCartBtn')?.addEventListener('click', () => addCart(false));
    document.getElementById('pdBuyNowBtn')?.addEventListener('click', () => addCart(true));
    document.querySelectorAll('.similar-add-cart').forEach(button => button.addEventListener('click', async () => {
        const id = button.dataset.id, quantity = 1;
        try {
            if (root.dataset.databaseCart === 'true') {
                const response = await fetch(ctx + '/api/cart', {method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded;charset=UTF-8'},body:new URLSearchParams({action:'add',productId:id,quantity:String(quantity)})});
                const result = await response.json(); if (!response.ok) throw new Error(result.message || 'Không thể thêm sản phẩm vào giỏ.');
            } else {
                const cart = JSON.parse(localStorage.getItem('AuraCraftCart') || '[]');
                const existing = cart.find(item => String(item.id) === id);
                if (existing) existing.quantity = Math.min(Number(button.dataset.stock || 99), Number(existing.quantity || 1) + 1);
                else cart.push({id:Number(id),name:button.dataset.name,price:Number(button.dataset.price),quantity:1,stock:Number(button.dataset.stock || 99),categoryName:button.dataset.category,shopName:button.dataset.shop,selected:true});
                localStorage.setItem('AuraCraftCart', JSON.stringify(cart));
            }
            window.dispatchEvent(new Event('auracraft:cart-updated'));
            button.textContent = 'Đã thêm vào giỏ'; setTimeout(() => button.textContent = 'Thêm giỏ hàng', 1500);
        } catch (error) { alert(error.message); }
    }));
    const reviewImageInput = document.getElementById('reviewImages');
    const reviewImagePreview = document.getElementById('reviewImagePreview');
    reviewImageInput?.addEventListener('change', () => {
        const files = Array.from(reviewImageInput.files || []);
        const validTypes = ['image/jpeg', 'image/png', 'image/webp'];
        if (files.length > 4 || files.some(file => !validTypes.includes(file.type) || file.size > 2 * 1024 * 1024)) {
            alert('Chọn tối đa 4 ảnh JPG, PNG hoặc WEBP, mỗi ảnh không quá 2 MB.');
            reviewImageInput.value = '';
            reviewImagePreview.replaceChildren();
            return;
        }
        reviewImagePreview.replaceChildren(...files.map(file => {
            const image = document.createElement('img');
            image.src = URL.createObjectURL(file);
            image.alt = 'Ảnh xem trước: ' + file.name;
            image.onload = () => URL.revokeObjectURL(image.src);
            return image;
        }));
    });
    // fetch(ctx + '/components/header.html').then(r => r.text()).then(html => {
    //     document.getElementById('header-placeholder').innerHTML = html.replace(/href="index\.html"/g, 'href="' + ctx + '/index.html"').replace(/href="login\.html"/g, 'href="' + ctx + '/pages/login.html"').replace(/href="profile\.html"/g, 'href="' + ctx + '/profile"').replace(/href="pages\/products"/g, 'href="' + ctx + '/pages/products"').replace(/href="cart\.jsp"/g, 'href="' + ctx + '/pages/cart.jsp"').replace(/href="pages\/cart\.jsp"/g, 'href="' + ctx + '/pages/cart.jsp"').replace(/href="\.\.\/products"/g, 'href="' + ctx + '/pages/products"')
    // });
    // fetch(ctx + '/components/footer.html').then(r => r.text()).then(html => {
    //     document.getElementById('footer-placeholder').innerHTML = html.replace(/href="index\.html"/g, 'href="' + ctx + '/index.html"').replace(/href="pages\/products"/g, 'href="' + ctx + '/pages/products"').replace(/href="\.\.\/products"/g, 'href="' + ctx + '/pages/products"')
    // });
</script>
<script>
    (() => {
        const toast = document.getElementById('reviewSuccessToast');
        if (!toast) return;
        const url = new URL(window.location.href);
        if (url.searchParams.has('review')) {
            url.searchParams.delete('review');
            history.replaceState(null, '', url.pathname + url.search + url.hash);
        }
        window.setTimeout(() => toast.classList.add('is-hiding'), 5000);
        toast.addEventListener('transitionend', event => {
            if (event.propertyName === 'opacity' && toast.classList.contains('is-hiding')) toast.remove();
        });
    })();
</script>
<style>
    .btn-wishlist { background: #fff; border: 1px solid #ddd; border-radius: 50%; width: 34px; height: 34px; cursor: pointer; color: #999; font-size: 16px; }
    .btn-wishlist.liked { color: #e53935; border-color: #e53935; background: #ffebee; }
</style>
<script>
    function toggleWishlist(productId, btn) {
        fetch('${pageContext.request.contextPath}/wishlist/toggle', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
                'X-Requested-With': 'XMLHttpRequest'
            },
            body: 'productId=' + encodeURIComponent(productId)
        })
            .then(res => {
                if (res.status === 401) {
                    window.location.href = '${pageContext.request.contextPath}/login';
                    return null;
                }
                return res.json();
            })
            .then(data => {
                if (data && data.success) {
                    btn.classList.toggle('liked', data.liked);
                }
            });
    }
</script>
<script src="${pageContext.request.contextPath}/assets/js/popup.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/site-shell.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/auth.js"></script>
</body>

</html>
